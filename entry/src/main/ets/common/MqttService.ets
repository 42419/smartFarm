import { socket } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import { CommonConstants } from './CommonConstants';

type MessageCallback = (topic: string, payload: string) => void;
type StatusCallback = (connected: boolean) => void;

interface RemainingLengthResult {
  value: number;
  offset: number;
}

interface DecodeOptions {
  stream: boolean;
}

export class MqttService {
  private static instance: MqttService;
  private tcp: socket.TCPSocket | null = null;
  private connected: boolean = false;
  private messageId: number = 0;
  private keepAliveTimer: number = -1;
  private reconnectTimer: number = -1;
  private messageCallback: MessageCallback | null = null;
  private statusCallback: StatusCallback | null = null;
  private receiveBuffer: Uint8Array = new Uint8Array(0);

  static getInstance(): MqttService {
    if (!MqttService.instance) {
      MqttService.instance = new MqttService();
    }
    return MqttService.instance;
  }

  setOnMessage(callback: MessageCallback): void {
    this.messageCallback = callback;
  }

  setOnStatus(callback: StatusCallback): void {
    this.statusCallback = callback;
  }

  isConnected(): boolean {
    return this.connected;
  }

  connect(): void {
    if (this.connected) return;

    try {
      this.tcp = socket.constructTCPSocketInstance();

      this.tcp.on('connect', () => {
        console.log('[EMQX] TCP connected');
        this.sendConnect();
      });

      this.tcp.on('message', (value: Object) => {
        const msg = value as Record<string, Object>;
        const data = msg['message'] as ArrayBuffer;
        this.handleIncoming(data);
      });

      this.tcp.on('close', () => {
        console.log('[EMQX] TCP closed');
        this.connected = false;
        this.stopKeepAlive();
        this.statusCallback?.(false);
        this.scheduleReconnect();
      });

      this.tcp.on('error', (err: BusinessError) => {
        console.error('[EMQX] TCP error:', err.code, err.message);
        this.connected = false;
        this.stopKeepAlive();
        this.scheduleReconnect();
      });

      console.log('[EMQX] Connecting to', CommonConstants.EMQX_HOST + ':' + CommonConstants.EMQX_PORT);
      const connectOpts: socket.TCPConnectOptions = {
        address: {
          address: CommonConstants.EMQX_HOST as string,
          port: CommonConstants.EMQX_PORT,
          family: 0
        } as socket.NetAddress,
        timeout: 30000
      };
      this.tcp.connect(connectOpts, (err: BusinessError) => {
        if (err) {
          console.error('[EMQX] TCP connect failed, code:', err.code, 'msg:', err.message);
          this.scheduleReconnect();
        }
      });
    } catch (e) {
      console.error('[EMQX] Socket create failed:', JSON.stringify(e));
      this.scheduleReconnect();
    }
  }

  private scheduleReconnect(): void {
    if (this.reconnectTimer !== -1) return;
    this.reconnectTimer = setTimeout(() => {
      this.reconnectTimer = -1;
      console.log('[EMQX] Reconnecting...');
      this.connect();
    }, 5000);
  }

  private sendConnect(): void {
    const clientId = CommonConstants.MQTT_CLIENT_ID;

    const protocolName = this.encodeString('MQTT');
    const protocolLevel = 4;
    // Connect flags: clean session=1, no will, no username, no password
    const connectFlags = 0x02;
    const keepAlive = 30;

    let payload = protocolName;
    payload = this.concatBytes(payload, new Uint8Array([protocolLevel]));
    payload = this.concatBytes(payload, new Uint8Array([connectFlags]));
    payload = this.concatBytes(payload, this.encodeUint16(keepAlive));
    payload = this.concatBytes(payload, this.encodeString(clientId));

    const fixedHeader = this.encodeFixedHeader(1, 0, payload.length);
    const packet = this.concatBytes(fixedHeader, payload);

    console.log('[EMQX] Sending CONNECT, packet length:', packet.length, 'hex:',
      this.toHex(packet));
    this.sendRaw(packet);
  }

  private toHex(data: Uint8Array): string {
    const len = Math.min(data.length, 64);
    let hex = '';
    for (let i = 0; i < len; i++) {
      hex += (data[i] >> 4).toString(16).toUpperCase();
      hex += (data[i] & 0x0F).toString(16).toUpperCase();
    }
    if (data.length > 64) hex += '...';
    return hex;
  }

  private handleIncoming(data: ArrayBuffer): void {
    const newData = new Uint8Array(data);
    console.log('[EMQX] Received', newData.length, 'bytes:', this.toHex(newData));
    this.receiveBuffer = this.concatBytes(this.receiveBuffer, newData);

    while (this.receiveBuffer.length >= 2) {
      const headerLen: RemainingLengthResult = this.decodeRemainingLengthOffset(this.receiveBuffer);
      const packetLen = headerLen.offset + headerLen.value;
      if (this.receiveBuffer.length < packetLen) break;

      const packet = this.receiveBuffer.slice(0, packetLen);
      this.receiveBuffer = this.receiveBuffer.slice(packetLen);

      const msgType = (packet[0] & 0xF0) >> 4;
      switch (msgType) {
        case 2:
          this.handleConnack(packet);
          break;
        case 3:
          this.handlePublish(packet);
          break;
        case 9:
          console.log('[EMQX] Subscribed OK, id:', (packet[headerLen.offset] << 8) | packet[headerLen.offset + 1]);
          break;
        case 13:
          break;
        default:
          console.log('[EMQX] Unknown msg type:', msgType);
      }
    }
  }

  private handleConnack(packet: Uint8Array): void {
    if (packet.length < 4) return;
    const returnCode = packet[3];
    if (returnCode === 0) {
      this.connected = true;
      console.log('[EMQX] Connected successfully');
      this.publish(CommonConstants.TOPIC_STATUS, '{"status":"online"}', true);
      this.subscribeToTopics();
      this.startKeepAlive();
      this.statusCallback?.(true);
    } else {
      console.error('[EMQX] Connection refused, code:', returnCode);
      this.connected = false;
    }
  }

  private handlePublish(packet: Uint8Array): void {
    const headerLenOffset: RemainingLengthResult = this.decodeRemainingLengthOffset(packet);
    let offset = headerLenOffset.offset;

    const topicLen = (packet[offset] << 8) | packet[offset + 1];
    offset += 2;
    const topic = this.decodeString(packet.slice(offset, offset + topicLen));
    offset += topicLen;

    const qos = (packet[0] & 0x06) >> 1;
    if (qos > 0) {
      offset += 2;
    }

    const payloadLen = packet.length - offset;
    const payload = this.decodeString(packet.slice(offset, offset + payloadLen));

    this.messageCallback?.(topic, payload);
  }

  private subscribeToTopics(): void {
    this.subscribe(CommonConstants.TOPIC_REPORT);
    this.subscribe(CommonConstants.TOPIC_STATUS);
  }

  subscribe(topic: string): void {
    this.messageId++;
    const mid = this.messageId % 65536;

    let payload = this.encodeString(topic);
    payload = this.concatBytes(payload, new Uint8Array([1]));

    const varHeader = this.encodeUint16(mid);
    const totalPayload = this.concatBytes(varHeader, payload);

    const fixedHeader = this.encodeFixedHeader(8, 2, totalPayload.length);
    const packet = this.concatBytes(fixedHeader, totalPayload);

    this.sendRaw(packet);
  }

  publish(topic: string, message: string, retained: boolean = false): void {
    this.messageId++;
    const mid = this.messageId % 65536;

    let flags = 3;
    flags |= (1 << 1);
    if (retained) flags |= 1;

    let payload = this.encodeString(topic);
    payload = this.concatBytes(payload, this.encodeUint16(mid));
    payload = this.concatBytes(payload, this.encodeRawString(message));

    const fixedHeader = this.encodeFixedHeader(flags, 0, payload.length);
    const packet = this.concatBytes(fixedHeader, payload);

    this.sendRaw(packet);
  }

  sendCommand(commandName: string, switchValue: string): void {
    const payload = `{"command_name":"${commandName}","paras":{"switch":"${switchValue}"}}`;
    this.publish(CommonConstants.TOPIC_COMMAND, payload);
  }

  private sendRaw(data: Uint8Array): void {
    if (this.tcp) {
      try {
        const buf: ArrayBuffer = data.buffer.slice(data.byteOffset, data.byteOffset + data.byteLength);
        const sendOpts: socket.TCPSendOptions = {
          data: buf
        };
        this.tcp.send(sendOpts, (err: BusinessError) => {
          if (err) {
            console.error('[EMQX] Send failed, code:', err.code, 'msg:', err.message);
          } else {
            console.log('[EMQX] Sent', data.length, 'bytes');
          }
        });
      } catch (e) {
        console.error('[EMQX] sendRaw exception:', JSON.stringify(e));
      }
    }
  }

  private startKeepAlive(): void {
    this.stopKeepAlive();
    this.keepAliveTimer = setInterval(() => {
      this.sendRaw(new Uint8Array([0xC0, 0x00]));
    }, 25000);
  }

  private stopKeepAlive(): void {
    if (this.keepAliveTimer !== -1) {
      clearInterval(this.keepAliveTimer);
      this.keepAliveTimer = -1;
    }
  }

  disconnect(): void {
    if (this.connected) {
      this.publish(CommonConstants.TOPIC_STATUS, '{"status":"offline"}', true);
      this.sendRaw(new Uint8Array([0xE0, 0x00]));
    }
    this.stopKeepAlive();
    this.tcp?.close();
    this.connected = false;
  }

  // --- MQTT protocol helpers ---

  private encodeFixedHeader(type: number, flags: number, remainingLength: number): Uint8Array {
    const header = new Uint8Array([(type << 4) | (flags & 0x0F)]);
    const rl = this.encodeRemainingLength(remainingLength);
    return this.concatBytes(header, rl);
  }

  private encodeRemainingLength(length: number): Uint8Array {
    const bytes: number[] = [];
    let x = length;
    do {
      let encoded = x % 128;
      x = Math.floor(x / 128);
      if (x > 0) encoded |= 0x80;
      bytes.push(encoded);
    } while (x > 0);
    return new Uint8Array(bytes);
  }

  private decodeRemainingLengthOffset(packet: Uint8Array): RemainingLengthResult {
    let multiplier = 1;
    let value = 0;
    let offset = 1;
    let encodedByte: number;
    do {
      if (offset >= packet.length) {
        const result: RemainingLengthResult = { value: 0, offset: 1 };
        return result;
      }
      encodedByte = packet[offset];
      value += (encodedByte & 127) * multiplier;
      multiplier *= 128;
      offset++;
      if (multiplier > 128 * 128 * 128) break;
    } while ((encodedByte & 0x80) !== 0);
    const result: RemainingLengthResult = { value: value, offset: offset };
    return result;
  }

  private encodeString(str: string): Uint8Array {
    return this.concatBytes(this.encodeUint16(str.length), this.encodeRawString(str));
  }

  private encodeUint16(value: number): Uint8Array {
    return new Uint8Array([(value >> 8) & 0xFF, value & 0xFF]);
  }

  private encodeRawString(str: string): Uint8Array {
    const encoder = new util.TextEncoder();
    return encoder.encodeInto(str);
  }

  private decodeString(bytes: Uint8Array): string {
    const decoder = util.TextDecoder.create('utf-8');
    const opts: DecodeOptions = { stream: false };
    return decoder.decodeWithStream(bytes, opts);
  }

  private concatBytes(a: Uint8Array, b: Uint8Array): Uint8Array {
    const result = new Uint8Array(a.length + b.length);
    result.set(a, 0);
    result.set(b, a.length);
    return result;
  }
}