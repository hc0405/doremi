# 音頻設置指南

## 📁 音頻文件準備

### 1. 創建音頻文件
您需要準備以下 MP3 音頻文件並放置在 `assets/audio/` 文件夾中：

#### 基本音符 (必需)
```
assets/audio/
├── c.mp3       # Do 音符 (C4 - 261.63 Hz)
├── d.mp3       # Re 音符 (D4 - 293.66 Hz)
├── e.mp3       # Mi 音符 (E4 - 329.63 Hz)
├── f.mp3       # Fa 音符 (F4 - 349.23 Hz)
├── g.mp3       # Sol 音符 (G4 - 392.00 Hz)
├── a.mp3       # La 音符 (A4 - 440.00 Hz)
├── b.mp3       # Si 音符 (B4 - 493.88 Hz)
```

#### 高音音符 (第2關需要)
```
├── c_high.mp3  # 高音 Do (C5 - 523.25 Hz)
├── d_high.mp3  # 高音 Re (D5 - 587.33 Hz)
├── e_high.mp3  # 高音 Mi (E5 - 659.25 Hz)
├── f_high.mp3  # 高音 Fa (F5 - 698.46 Hz)
├── g_high.mp3  # 高音 Sol (G5 - 783.99 Hz)
├── a_high.mp3  # 高音 La (A5 - 880.00 Hz)
├── b_high.mp3  # 高音 Si (B5 - 987.77 Hz)
```

#### 低音音符 (第2關需要)
```
├── c_low.mp3   # 低音 Do (C3 - 130.81 Hz)
├── d_low.mp3   # 低音 Re (D3 - 146.83 Hz)
├── e_low.mp3   # 低音 Mi (E3 - 164.81 Hz)
├── f_low.mp3   # 低音 Fa (F3 - 174.61 Hz)
├── g_low.mp3   # 低音 Sol (G3 - 196.00 Hz)
├── a_low.mp3   # 低音 La (A3 - 220.00 Hz)
├── b_low.mp3   # 低音 Si (B3 - 246.94 Hz)
```

#### 升降音 (第3關需要)
```
├── c_sharp.mp3 # Do# (C#4 - 277.18 Hz)
├── d_sharp.mp3 # Re# (D#4 - 311.13 Hz)
├── f_sharp.mp3 # Fa# (F#4 - 369.99 Hz)
├── g_sharp.mp3 # Sol# (G#4 - 415.30 Hz)
├── a_sharp.mp3 # La# (A#4 - 466.16 Hz)
├── d_flat.mp3  # Re♭ (D♭4 - 277.18 Hz)
├── e_flat.mp3  # Mi♭ (E♭4 - 311.13 Hz)
├── g_flat.mp3  # Sol♭ (G♭4 - 369.99 Hz)
├── a_flat.mp3  # La♭ (A♭4 - 415.30 Hz)
├── b_flat.mp3  # Si♭ (B♭4 - 466.16 Hz)
```

#### 音效文件
```
├── correct.mp3 # 答對時的音效
└── wrong.mp3   # 答錯時的音效
```

## 🎵 音頻文件來源建議

### 1. 線上音頻生成器
- **Online Tone Generator**: https://onlinetonegenerator.com/
- **Sine Wave Generator**: https://www.szynalski.com/tone-generator/
- **Audacity**: 免費音頻編輯軟體，可以生成純音調

### 2. 使用 Audacity 生成音符
1. 下載並安裝 Audacity
2. 選擇 `Generate` > `Tone`
3. 設置對應的頻率和持續時間（建議 1-2 秒）
4. 導出為 MP3 格式

### 3. 音符頻率參考表
```
C4 (Do):    261.63 Hz
C#4/D♭4:    277.18 Hz
D4 (Re):    293.66 Hz
D#4/E♭4:    311.13 Hz
E4 (Mi):    329.63 Hz
F4 (Fa):    349.23 Hz
F#4/G♭4:    369.99 Hz
G4 (Sol):   392.00 Hz
G#4/A♭4:    415.30 Hz
A4 (La):    440.00 Hz
A#4/B♭4:    466.16 Hz
B4 (Si):    493.88 Hz
```

## 🔧 實施步驟

### 1. 準備音頻文件
- 將所有 MP3 文件放入 `assets/audio/` 文件夾
- 確保文件名稱與上述列表完全一致

### 2. 測試音頻播放
- 運行應用程式
- 檢查控制台輸出，確認音頻文件正確載入
- 如果某個音頻文件缺失，會回退到模擬播放

### 3. 音頻品質建議
- **採樣率**: 44.1 kHz
- **位元率**: 128 kbps 或更高
- **持續時間**: 1-2 秒
- **格式**: MP3
- **音量**: 統一音量，避免某些音符過大或過小

## 🎹 進階功能

### 1. 添加靜音按鈕
可以在遊戲中添加靜音/取消靜音功能：

```dart
// 在遊戲中調用
audioManager.toggleMute();
```

### 2. 音量控制
可以擴展 AudioManager 來支援音量控制：

```dart
await _audioPlayer.setVolume(0.5); // 50% 音量
```

### 3. 音頻預載入
為了更好的性能，可以預載入所有音頻文件：

```dart
// 在遊戲開始時預載入音頻
await _audioPlayer.setSource(AssetSource('audio/c.mp3'));
```

## ⚠️ 注意事項

1. **文件大小**: 保持音頻文件小巧，避免影響應用程式大小
2. **版權**: 確保使用的音頻文件沒有版權問題
3. **測試**: 在不同設備上測試音頻播放效果
4. **回退機制**: 代碼已包含回退機制，如果音頻文件不存在會顯示錯誤訊息但不會崩潰

## 🚀 快速開始

1. 創建 `assets/audio/` 文件夾
2. 至少添加基本的 7 個音符文件 (c.mp3 到 b.mp3)
3. 添加 correct.mp3 和 wrong.mp3 音效文件
4. 運行 `flutter pub get`
5. 測試應用程式

完成這些步驟後，您的 DoReMi 遊戲就會有真實的音頻播放功能了！
