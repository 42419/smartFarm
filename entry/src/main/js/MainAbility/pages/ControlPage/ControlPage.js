/*
 * Copyright (c) 2023 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import router from '@system.router';

export default {
  data: {
    // 定时器
    interval: null,

    // 数据长度
    dataLength: 10,

    // 数据历史记录
    temperatureHistory: [],
    humidityHistory: [],
    illuminationHistory: [],

    // 温度图表数据
    temperatureData: null,

    // 湿度图表数据
    humidityData: null,

    // 光照强度图表数据
    illuminationData: null,

    // 温度统计信息
    tempStats: {
      max: 25,
      min: 25,
      avg: 25.0
    },

    // 湿度统计信息
    humidityStats: {
      max: 50,
      min: 50,
      avg: 50.0
    },

    // 光照强度统计信息
    illuminationStats: {
      max: 400,
      min: 400,
      avg: 400.0
    },

    // 线性图表样式
    lineOps: {
      xAxis: {
        min: 0,
        max: 11,
        display: false
      },
      yAxis: {
        min: 0,
        max: 100,
        display: false
      },
      series: {
        lineStyle: {
          width: '2px',
          smooth: true
        },
        headPoint: {
          shape: 'circle',
          size: 4,
          strokeWidth: 2,
          fillColor: '#FFFFFF',
          strokeColor: '#0A59F7',
          display: true
        },
        loop: {
          margin: 1,
          gradient: true
        }
      }
    }
  },

  /**
   * 初始化
   */
  onInit() {
    this.initializeHistoryData();
    this.updateChartData();
  },

  /**
   * 初始化历史数据
   */
  initializeHistoryData() {
    // 初始化10个数据点
    for (let i = 0; i < this.dataLength; i++) {
      this.temperatureHistory.push(25);
      this.humidityHistory.push(50);
      this.illuminationHistory.push(400);
    }
  },

  /**
   * 更新图表数据
   */
  updateChartData() {
    // 更新温度数据
    const tempDataArray = [];
    for (let i = 0; i < this.temperatureHistory.length; i++) {
      const obj = {
        'value': this.temperatureHistory[i],
        'pointStyle': {
          'shape': 'circle',
          'size': 4,
          'fillColor': '#FFFFFF',
          'strokeColor': '#FF6600'
        }
      };
      tempDataArray.push(obj);
    }
    this.temperatureData = [
      {
        strokeColor: '#FF6600',
        fillColor: '#FF6600',
        data: tempDataArray,
        gradient: true
      }
    ];

    // 更新湿度数据
    const humidityDataArray = [];
    for (let i = 0; i < this.humidityHistory.length; i++) {
      const obj = {
        'value': this.humidityHistory[i],
        'pointStyle': {
          'shape': 'circle',
          'size': 4,
          'fillColor': '#FFFFFF',
          'strokeColor': '#007DFF'
        }
      };
      humidityDataArray.push(obj);
    }
    this.humidityData = [
      {
        strokeColor: '#007DFF',
        fillColor: '#007DFF',
        data: humidityDataArray,
        gradient: true
      }
    ];

    // 更新光照强度数据
    const illuminationDataArray = [];
    for (let i = 0; i < this.illuminationHistory.length; i++) {
      const obj = {
        'value': this.illuminationHistory[i],
        'pointStyle': {
          'shape': 'circle',
          'size': 4,
          'fillColor': '#FFFFFF',
          'strokeColor': '#FFAA00'
        }
      };
      illuminationDataArray.push(obj);
    }
    this.illuminationData = [
      {
        strokeColor: '#FFAA00',
        fillColor: '#FFAA00',
        data: illuminationDataArray,
        gradient: true
      }
    ];

    // 更新统计信息
    this.updateStats();
  },

  /**
   * 更新统计信息
   */
  updateStats() {
    // 温度统计
    const tempMax = Math.max(...this.temperatureHistory);
    const tempMin = Math.min(...this.temperatureHistory);
    const tempAvg = (this.temperatureHistory.reduce((a, b) => a + b, 0) / this.temperatureHistory.length).toFixed(1);
    this.tempStats = {
      max: tempMax,
      min: tempMin,
      avg: tempAvg
    };

    // 湿度统计
    const humidityMax = Math.max(...this.humidityHistory);
    const humidityMin = Math.min(...this.humidityHistory);
    const humidityAvg = (this.humidityHistory.reduce((a, b) => a + b, 0) / this.humidityHistory.length).toFixed(1);
    this.humidityStats = {
      max: humidityMax,
      min: humidityMin,
      avg: humidityAvg
    };

    // 光照强度统计
    const illuminationMax = Math.max(...this.illuminationHistory);
    const illuminationMin = Math.min(...this.illuminationHistory);
    const illuminationAvg = (this.illuminationHistory.reduce((a, b) => a + b, 0) / this.illuminationHistory.length).toFixed(1);
    this.illuminationStats = {
      max: illuminationMax,
      min: illuminationMin,
      avg: illuminationAvg
    };
  },

  /**
   * 回调函数：切换开关状态
   */
  change(event) {
    if (event.checked) {
      this.interval = setInterval(() => {
        // 更新数据
        this.updateData();
      }, 5000);
    } else {
      clearInterval(this.interval);
    }
  },

  /**
   * 更新数据
   */
  updateData() {
    // 生成随机数据模拟传感器数据
    const temp = Math.floor(Math.random() * 15 + 20); // 20-35度
    const humidity = Math.floor(Math.random() * 30 + 40); // 40-70%
    const illumination = Math.floor(Math.random() * 400 + 200); // 200-600 lux

    // 更新历史记录，保持最多10个数据点
    this.temperatureHistory.push(temp);
    if (this.temperatureHistory.length > this.dataLength) {
      this.temperatureHistory.shift();
    }

    this.humidityHistory.push(humidity);
    if (this.humidityHistory.length > this.dataLength) {
      this.humidityHistory.shift();
    }

    this.illuminationHistory.push(illumination);
    if (this.illuminationHistory.length > this.dataLength) {
      this.illuminationHistory.shift();
    }

    // 更新图表数据
    this.updateChartData();
  }
};