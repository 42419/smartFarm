/**
 * 图表绘制工具类
 * 封装曲线图绘制逻辑，供多个页面复用
 */

// Canvas大小结构
export interface CanvasSize {
  width: number;
  height: number;
  dpr: number;
}

// 图表配置选项
export interface ChartOptions {
  color?: string; // 线条颜色
  strokeWidth?: number; // 线条宽度
  showPoints?: boolean; // 是否显示数据点
  pointRadius?: number; // 数据点半径
  gridColor?: string; // 网格线颜色
  gridLines?: number; // 网格线数量
  leftPadding?: number; // 左内边距
  rightPadding?: number; // 右内边距
  topPadding?: number; // 上内边距
  bottomPadding?: number; // 下内边距
  showYAxisLabels?: boolean; // 是否显示Y轴标签
  unit?: string; // 数据单位
  pointInterval?: number; // 数据点显示间隔
  selectedIndex?: number; // 选中的数据点索引
  showTooltip?: boolean; // 是否显示提示框
}

// 默认图表配置
const DEFAULT_CHART_OPTIONS: ChartOptions = {
  color: '#FF6600',
  strokeWidth: 2,
  showPoints: true,
  pointRadius: 3,
  gridColor: '#E0E0E0',
  gridLines: 5,
  leftPadding: 12,
  rightPadding: 10,
  topPadding: 10,
  bottomPadding: 24,
  showYAxisLabels: false,
  unit: '',
  pointInterval: 0,
  selectedIndex: -1,
  showTooltip: false
};

/**
 * 设置Canvas画布
 * @param ctx Canvas上下文
 * @param cssWidth CSS宽度
 * @param cssHeight CSS高度
 * @param dpr 设备像素比
 * @returns Canvas尺寸信息
 */
export function setupCanvas(
  ctx: CanvasRenderingContext2D,
  cssWidth: number,
  cssHeight: number,
  dpr: number = 1
): CanvasSize {
  const width = Math.max(1, Math.floor(cssWidth));
  const height = Math.max(1, Math.floor(cssHeight));
  const actualDpr = dpr || 1;

  try {
    ctx.scale(actualDpr, actualDpr);
  } catch (e) {
    console.warn('Canvas缩放失败:', e);
  }

  const result: CanvasSize = {
    width: width,
    height: height,
    dpr: actualDpr
  };

  return result;
}

/**
 * 根据触摸坐标计算最近的数据点索引
 * @param touchX 触摸点X坐标
 * @param touchY 触摸点Y坐标
 * @param canvasWidth 画布宽度
 * @param canvasHeight 画布高度
 * @param data 数据数组
 * @param options 图表配置选项
 * @returns 最近的数据点索引，如果没有找到返回-1
 */
export function findNearestDataPoint(
  touchX: number,
  touchY: number,
  canvasWidth: number,
  canvasHeight: number,
  data: number[],
  options?: ChartOptions
): number {
  if (!data || data.length === 0) {
    return -1;
  }

  const leftPadding = options?.leftPadding !== undefined ? options.leftPadding : DEFAULT_CHART_OPTIONS.leftPadding!;
  const rightPadding = options?.rightPadding !== undefined ? options.rightPadding : DEFAULT_CHART_OPTIONS.rightPadding!;
  const topPadding = options?.topPadding !== undefined ? options.topPadding : DEFAULT_CHART_OPTIONS.topPadding!;
  const bottomPadding =
    options?.bottomPadding !== undefined ? options.bottomPadding : DEFAULT_CHART_OPTIONS.bottomPadding!;

  const drawableWidth = canvasWidth - leftPadding - rightPadding;


  // 计算触摸点对应的数据索引
  const relativeX = touchX - leftPadding;
  if (relativeX < 0 || relativeX > drawableWidth) {
    return -1;
  }

  // 计算最近的数据点
  const pointSpacing = drawableWidth / (data.length - 1);
  const nearestIndex = Math.round(relativeX / pointSpacing);

  if (nearestIndex >= 0 && nearestIndex < data.length) {
    return nearestIndex;
  }

  return -1;
}

/**
 * 绘制折线图
 * @param ctx Canvas上下文
 * @param canvasWidth 画布宽度
 * @param canvasHeight 画布高度
 * @param data 数据数组
 * @param options 图表配置选项
 */
export function drawLineChart(
  ctx: CanvasRenderingContext2D,
  canvasWidth: number,
  canvasHeight: number,
  data: number[],
  options?: ChartOptions
): void {
  if (!ctx) {
    console.warn('Canvas上下文不存在');
    return;
  }

  // 合并配置（手动合并以避免扩展运算符错误）
  const opts: ChartOptions = {
    color: options?.color !== undefined ? options.color : DEFAULT_CHART_OPTIONS.color,
    strokeWidth: options?.strokeWidth !== undefined ? options.strokeWidth : DEFAULT_CHART_OPTIONS.strokeWidth,
    showPoints: options?.showPoints !== undefined ? options.showPoints : DEFAULT_CHART_OPTIONS.showPoints,
    pointRadius: options?.pointRadius !== undefined ? options.pointRadius : DEFAULT_CHART_OPTIONS.pointRadius,
    gridColor: options?.gridColor !== undefined ? options.gridColor : DEFAULT_CHART_OPTIONS.gridColor,
    gridLines: options?.gridLines !== undefined ? options.gridLines : DEFAULT_CHART_OPTIONS.gridLines,
    leftPadding: options?.leftPadding !== undefined ? options.leftPadding : DEFAULT_CHART_OPTIONS.leftPadding,
    rightPadding: options?.rightPadding !== undefined ? options.rightPadding : DEFAULT_CHART_OPTIONS.rightPadding,
    topPadding: options?.topPadding !== undefined ? options.topPadding : DEFAULT_CHART_OPTIONS.topPadding,
    bottomPadding: options?.bottomPadding !== undefined ? options.bottomPadding : DEFAULT_CHART_OPTIONS.bottomPadding,
    showYAxisLabels: options?.showYAxisLabels !== undefined ? options.showYAxisLabels :
      DEFAULT_CHART_OPTIONS.showYAxisLabels,
    unit: options?.unit !== undefined ? options.unit : DEFAULT_CHART_OPTIONS.unit,
    pointInterval: options?.pointInterval !== undefined ? options.pointInterval : DEFAULT_CHART_OPTIONS.pointInterval
  };

  // 处理空数据
  if (!data || data.length === 0) {
    drawEmptyChart(ctx, canvasWidth, canvasHeight);
    return;
  }

  // 计算数据范围
  const maxValue = Math.max(...data);
  const minValue = Math.min(...data);
  const valueRange = maxValue === minValue ? 1 : (maxValue - minValue);

  // 清空画布并绘制背景
  ctx.clearRect(0, 0, canvasWidth, canvasHeight);
  ctx.fillStyle = '#FFFFFF';
  ctx.fillRect(0, 0, canvasWidth, canvasHeight);

  // 计算绘图区域
  const leftPadding = opts.leftPadding!;
  const rightPadding = opts.rightPadding!;
  const topPadding = opts.topPadding!;
  const bottomPadding = opts.bottomPadding!;
  const drawableWidth = canvasWidth - leftPadding - rightPadding;
  const drawableHeight = canvasHeight - topPadding - bottomPadding;

  // 绘制网格线
  drawGridLines(ctx, opts.gridLines!, leftPadding, rightPadding, topPadding, bottomPadding,
    canvasWidth, canvasHeight, opts.gridColor!);

  // 绘制Y轴标签（如果需要）
  if (opts.showYAxisLabels) {
    drawYAxisLabels(ctx, maxValue, minValue, opts.gridLines!, leftPadding, topPadding,
      drawableHeight, opts.unit || '');
  }

  // 绘制折线
  drawLine(ctx, data, maxValue, minValue, valueRange, leftPadding, topPadding,
    drawableWidth, drawableHeight, opts.color!, opts.strokeWidth!);

  // 绘制数据点
  if (opts.showPoints) {
    drawDataPoints(ctx, data, maxValue, minValue, valueRange, leftPadding, topPadding,
      drawableWidth, drawableHeight, opts.color!, opts.pointRadius!,
      opts.pointInterval || 0);
  }

  // 绘制选中点的高亮和提示框
  if (opts.selectedIndex !== undefined && opts.selectedIndex >= 0 && opts.selectedIndex < data.length) {
    drawSelectedPoint(ctx, data, maxValue, minValue, valueRange, leftPadding, topPadding,
      drawableWidth, drawableHeight, opts.selectedIndex, opts.color!, opts.unit || '');
  }
}

/**
 * 绘制空图表提示
 */
function drawEmptyChart(ctx: CanvasRenderingContext2D, width: number, height: number): void {
  ctx.clearRect(0, 0, width, height);
  ctx.fillStyle = '#FFFFFF';
  ctx.fillRect(0, 0, width, height);
  ctx.fillStyle = '#999999';
  ctx.font = '14px sans-serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText('暂无数据', width / 2, height / 2);
}

/**
 * 绘制网格线
 */
function drawGridLines(
  ctx: CanvasRenderingContext2D,
  gridLines: number,
  leftPadding: number,
  rightPadding: number,
  topPadding: number,
  bottomPadding: number,
  canvasWidth: number,
  canvasHeight: number,
  gridColor: string
): void {
  ctx.strokeStyle = gridColor;
  ctx.lineWidth = 1;

  const drawableHeight = canvasHeight - topPadding - bottomPadding;
  const drawableWidth = canvasWidth - leftPadding - rightPadding;

  // 绘制水平网格线
  for (let i = 0; i <= gridLines; i++) {
    const y = topPadding + (drawableHeight / gridLines) * i;
    ctx.beginPath();
    ctx.moveTo(leftPadding, y);
    ctx.lineTo(leftPadding + drawableWidth, y);
    ctx.stroke();
  }
}

/**
 * 绘制Y轴标签
 */
function drawYAxisLabels(
  ctx: CanvasRenderingContext2D,
  maxValue: number,
  minValue: number,
  gridLines: number,
  leftPadding: number,
  topPadding: number,
  drawableHeight: number,
  unit: string
): void {
  ctx.fillStyle = '#666666';
  ctx.font = '12px sans-serif';
  ctx.textAlign = 'right';
  ctx.textBaseline = 'middle';

  for (let i = 0; i <= gridLines; i++) {
    const y = topPadding + (drawableHeight / gridLines) * i;
    const value = maxValue - ((maxValue - minValue) / gridLines) * i;
    const labelText = `${value.toFixed(1)}${unit}`;
    ctx.fillText(labelText, leftPadding - 8, y);
  }
}

/**
 * 绘制折线
 */
function drawLine(
  ctx: CanvasRenderingContext2D,
  data: number[],
  maxValue: number,
  minValue: number,
  valueRange: number,
  leftPadding: number,
  topPadding: number,
  drawableWidth: number,
  drawableHeight: number,
  color: string,
  strokeWidth: number
): void {
  if (data.length < 2) {
    return;
  }

  ctx.strokeStyle = color;
  ctx.lineWidth = strokeWidth;
  ctx.beginPath();

  for (let i = 0; i < data.length; i++) {
    const x = leftPadding + (drawableWidth / (data.length - 1)) * i;
    const y = topPadding + (1 - (data[i] - minValue) / valueRange) * drawableHeight;

    if (i === 0) {
      ctx.moveTo(x, y);
    } else {
      ctx.lineTo(x, y);
    }
  }

  ctx.stroke();
}

/**
 * 绘制数据点
 */
function drawDataPoints(
  ctx: CanvasRenderingContext2D,
  data: number[],
  maxValue: number,
  minValue: number,
  valueRange: number,
  leftPadding: number,
  topPadding: number,
  drawableWidth: number,
  drawableHeight: number,
  color: string,
  pointRadius: number,
  pointInterval: number
): void {
  if (data.length === 0) {
    return;
  }

  // 计算点的显示间隔
  const interval = pointInterval > 0 ? pointInterval : Math.max(1, Math.floor(data.length / 8));

  ctx.fillStyle = color;

  // 绘制间隔点
  for (let i = 0; i < data.length; i += interval) {
    const x = leftPadding + (drawableWidth / (data.length - 1)) * i;
    const y = topPadding + (1 - (data[i] - minValue) / valueRange) * drawableHeight;

    // 绘制点
    ctx.beginPath();
    ctx.arc(x, y, pointRadius, 0, 2 * Math.PI);
    ctx.fill();

    // 白色边框
    ctx.strokeStyle = '#FFFFFF';
    ctx.lineWidth = 1.5;
    ctx.stroke();
  }

  // 确保最后一个点总是显示
  if (data.length > 1) {
    const lastIndex = data.length - 1;
    const x = leftPadding + drawableWidth;
    const y = topPadding + (1 - (data[lastIndex] - minValue) / valueRange) * drawableHeight;

    ctx.fillStyle = color;
    ctx.beginPath();
    ctx.arc(x, y, pointRadius, 0, 2 * Math.PI);
    ctx.fill();

    ctx.strokeStyle = '#FFFFFF';
    ctx.lineWidth = 1.5;
    ctx.stroke();
  }
}

/**
 * 绘制选中的数据点（高亮显示）
 */
function drawSelectedPoint(
  ctx: CanvasRenderingContext2D,
  data: number[],
  maxValue: number,
  minValue: number,
  valueRange: number,
  leftPadding: number,
  topPadding: number,
  drawableWidth: number,
  drawableHeight: number,
  selectedIndex: number,
  color: string,
  unit: string
): void {
  const x = leftPadding + (drawableWidth / (data.length - 1)) * selectedIndex;
  const y = topPadding + (1 - (data[selectedIndex] - minValue) / valueRange) * drawableHeight;

  // 绘制高亮圆圈（更大的圆）
  ctx.fillStyle = color;
  ctx.beginPath();
  ctx.arc(x, y, 6, 0, 2 * Math.PI);
  ctx.fill();

  // 白色边框
  ctx.strokeStyle = '#FFFFFF';
  ctx.lineWidth = 2;
  ctx.stroke();

  // 绘制提示框
  const value = data[selectedIndex];
  const text = `${selectedIndex}:00 - ${value}${unit}`;

  // 测量文本宽度
  ctx.font = '12px sans-serif';
  const textWidth = ctx.measureText(text).width;
  const tooltipWidth = textWidth + 16;
  const tooltipHeight = 24;

  // 计算提示框位置（避免超出边界）
  let tooltipX = x - tooltipWidth / 2;
  let tooltipY = y - tooltipHeight - 10;

  // 边界检查
  if (tooltipX < 5) {
    tooltipX = 5;
  }
  if (tooltipX + tooltipWidth > drawableWidth + leftPadding - 5) {
    tooltipX = drawableWidth + leftPadding - tooltipWidth - 5;
  }
  if (tooltipY < 5) {
    tooltipY = y + 15;
  }

  // 绘制提示框背景
  ctx.fillStyle = 'rgba(0, 0, 0, 0.8)';
  ctx.beginPath();
  ctx.roundRect(tooltipX, tooltipY, tooltipWidth, tooltipHeight, 4);
  ctx.fill();

  // 绘制文本
  ctx.fillStyle = '#FFFFFF';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillText(text, tooltipX + tooltipWidth / 2, tooltipY + tooltipHeight / 2);
}

/**
 * 绘制24小时数据图表（专用于每日数据）
 * @param ctx Canvas上下文
 * @param canvasWidth 画布宽度
 * @param canvasHeight 画布高度
 * @param data 24小时数据数组
 * @param options 图表配置选项
 */
export function draw24HourChart(
  ctx: CanvasRenderingContext2D,
  canvasWidth: number,
  canvasHeight: number,
  data: number[],
  options?: ChartOptions
): void {
  // 如果数据不是24个点，使用通用绘制方法
  if (!data || data.length !== 24) {
    drawLineChart(ctx, canvasWidth, canvasHeight, data, options);
    return;
  }

  // 每2小时显示一个点，优化显示效果
  const filteredData = data.filter((_, index) => index % 2 === 0);

  // 使用通用绘制方法
  drawLineChart(ctx, canvasWidth, canvasHeight, filteredData, options);
}

/**
 * 温度图表绘制（预设配置）
 */
export function drawTemperatureChart(
  ctx: CanvasRenderingContext2D,
  canvasWidth: number,
  canvasHeight: number,
  data: number[],
  selectedIndex?: number
): void {
  const options: ChartOptions = {
    color: '#FF6600',
    strokeWidth: 2,
    showPoints: true,
    pointRadius: 3,
    unit: '°C',
    selectedIndex: selectedIndex,
    showTooltip: selectedIndex !== undefined && selectedIndex >= 0
  };

  drawLineChart(ctx, canvasWidth, canvasHeight, data, options);
}

/**
 * 湿度图表绘制（预设配置）
 */
export function drawHumidityChart(
  ctx: CanvasRenderingContext2D,
  canvasWidth: number,
  canvasHeight: number,
  data: number[],
  selectedIndex?: number
): void {
  const options: ChartOptions = {
    color: '#007DFF',
    strokeWidth: 2,
    showPoints: true,
    pointRadius: 3,
    unit: '%',
    selectedIndex: selectedIndex,
    showTooltip: selectedIndex !== undefined && selectedIndex >= 0
  };

  drawLineChart(ctx, canvasWidth, canvasHeight, data, options);
}

/**
 * 光照强度图表绘制（预设配置）
 */
export function drawIlluminationChart(
  ctx: CanvasRenderingContext2D,
  canvasWidth: number,
  canvasHeight: number,
  data: number[],
  selectedIndex?: number
): void {
  const options: ChartOptions = {
    color: '#4CAF50',
    strokeWidth: 2,
    showPoints: true,
    pointRadius: 3,
    unit: 'lux',
    selectedIndex: selectedIndex,
    showTooltip: selectedIndex !== undefined && selectedIndex >= 0
  };

  drawLineChart(ctx, canvasWidth, canvasHeight, data, options);
}

/**
 * 降雨概率图表绘制（预设配置）
 * 纵向总共有6条横线，分别代表0%, 20%, 40%, 60%, 80%, 100%
 */
export function drawRainfallChart(
  ctx: CanvasRenderingContext2D,
  canvasWidth: number,
  canvasHeight: number,
  data: number[]
): void {
  if (!ctx) {
    console.warn('Canvas上下文不存在');
    return;
  }

  // 处理空数据
  if (!data || data.length === 0) {
    drawEmptyChart(ctx, canvasWidth, canvasHeight);
    return;
  }

  // 清空画布并绘制背景
  ctx.clearRect(0, 0, canvasWidth, canvasHeight);
  ctx.fillStyle = '#FFFFFF';
  ctx.fillRect(0, 0, canvasWidth, canvasHeight);

  // 设置图表参数
  const leftPadding = 40;
  const rightPadding = 20;
  const topPadding = 20;
  const bottomPadding = 30;
  const drawableWidth = canvasWidth - leftPadding - rightPadding;
  const drawableHeight = canvasHeight - topPadding - bottomPadding;

  // 绘制6条水平网格线和Y轴标签（0%, 20%, 40%, 60%, 80%, 100%）
  ctx.strokeStyle = '#E0E0E0';
  ctx.lineWidth = 1;
  ctx.fillStyle = '#666666';
  ctx.font = '12px sans-serif';
  ctx.textAlign = 'right';
  ctx.textBaseline = 'middle';

  const gridLines = 5; // 5个间隔，6条线
  for (let i = 0; i <= gridLines; i++) {
    const y = topPadding + (drawableHeight / gridLines) * i;

    // 绘制水平网格线
    ctx.beginPath();
    ctx.moveTo(leftPadding, y);
    ctx.lineTo(leftPadding + drawableWidth, y);
    ctx.stroke();

    // 绘制Y轴标签（0%, 20%, 40%, 60%, 80%, 100%）
    const value = 100 - (100 / gridLines) * i;
    ctx.fillText(`${value}%`, leftPadding - 8, y);
  }

  // 绘制降雨概率曲线
  if (data.length > 0) {
    // 确保数据在0-100范围内
    const normalizedData = data.map(value => Math.max(0, Math.min(100, value)));

    // 绘制曲线
    ctx.strokeStyle = '#2196F3';
    ctx.lineWidth = 2;
    ctx.beginPath();

    for (let i = 0; i < normalizedData.length; i++) {
      const x = leftPadding + (drawableWidth / (normalizedData.length - 1)) * i;
      // 严格按照0-100%的比例绘制
      const y = topPadding + (1 - normalizedData[i] / 100) * drawableHeight;

      if (i === 0) {
        ctx.moveTo(x, y);
      } else {
        ctx.lineTo(x, y);
      }
    }

    ctx.stroke();

    // 绘制数据点
    ctx.fillStyle = '#2196F3';
    const pointInterval = Math.max(1, Math.floor(normalizedData.length / 8));

    for (let i = 0; i < normalizedData.length; i += pointInterval) {
      const x = leftPadding + (drawableWidth / (normalizedData.length - 1)) * i;
      const y = topPadding + (1 - normalizedData[i] / 100) * drawableHeight;

      // 绘制点
      ctx.beginPath();
      ctx.arc(x, y, 3, 0, 2 * Math.PI);
      ctx.fill();

      // 白色边框
      ctx.strokeStyle = '#FFFFFF';
      ctx.lineWidth = 1.5;
      ctx.stroke();
    }

    // 确保最后一个点总是显示
    if (normalizedData.length > 1) {
      const lastIndex = normalizedData.length - 1;
      const x = leftPadding + drawableWidth;
      const y = topPadding + (1 - normalizedData[lastIndex] / 100) * drawableHeight;

      ctx.fillStyle = '#2196F3';
      ctx.beginPath();
      ctx.arc(x, y, 3, 0, 2 * Math.PI);
      ctx.fill();

      ctx.strokeStyle = '#FFFFFF';
      ctx.lineWidth = 1.5;
      ctx.stroke();
    }
  }
}
