// 口语跟读：听范例、录音、回听与自评（不是自动发音评分）
import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../app_state.dart';
import '../common.dart';
import '../models.dart';
import '../pronunciation.dart';
import '../speech_service.dart';

class _ShadowItem {
  final Scene scene;
  final SceneVariant variant;
  final bool formal;
  _ShadowItem(this.scene, this.variant, this.formal);
  String get key => '${scene.id}:${formal ? 'p' : 'c'}';
}

class ShadowingPage extends StatefulWidget {
  final ContentRepository repo;
  final AppState state;
  final Scene? initialScene;
  final bool? initialFormal;
  const ShadowingPage({super.key, required this.repo, required this.state, this.initialScene, this.initialFormal});

  @override
  State<ShadowingPage> createState() => _ShadowingPageState();
}

class _ShadowingPageState extends State<ShadowingPage> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<void>? _completeSub;
  final List<_ShadowItem> _items = [];
  int _index = 0;
  bool _recording = false;
  bool _playing = false;
  bool _hasTake = false;
  bool _busy = false;
  bool _hideCn = false;
  int _elapsed = 0;
  int? _rating;
  String? _takePath;
  String? _error;
  Timer? _timer;
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechReady = false;
  bool _listening = false;
  String _recognized = '';
  double? _similarity;
  String? _speechMessage;
  bool _speechError = false;

  @override
  void initState() {
    super.initState();
    for (final s in widget.repo.scenes) {
      _items.add(_ShadowItem(s, s.formal, true));
      _items.add(_ShadowItem(s, s.casual, false));
    }
    if (widget.initialScene != null) {
      final wanted = _items.indexWhere((x) =>
          x.scene.id == widget.initialScene!.id &&
          (widget.initialFormal == null || x.formal == widget.initialFormal));
      if (wanted >= 0) _index = wanted;
    }
    _rating = widget.state.shadowingRating(_current.key);
    _completeSub = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  _ShadowItem get _current => _items[_index];

  @override
  void dispose() {
    _timer?.cancel();
    _completeSub?.cancel();
    unawaited(_recorder.stop().catchError((_) => null));
    unawaited(_recorder.dispose());
    unawaited(_player.stop().catchError((_) => null));
    unawaited(_player.dispose());
    unawaited(_deleteTakeFile());
    unawaited(_speech.cancel().catchError((_) {}));
    super.dispose();
  }

  Future<void> _deleteTakeFile() async {
    final p = _takePath;
    if (p == null) return;
    try {
      final f = File(p);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  Future<void> _clearTake() async {
    _timer?.cancel();
    _timer = null;
    try {
      await _player.stop();
    } catch (_) {}
    await _deleteTakeFile();
    _takePath = null;
    _hasTake = false;
    _playing = false;
    _elapsed = 0;
    _error = null;
  }

  Future<void> _speak({double rate = 0.45}) async {
    if (_recording) {
      showSnack(context, '正在录音，先停止录音再播放范例。');
      return;
    }
    try {
      await _player.stop();
    } catch (_) {}
    final ok = await SpeechService.instance.speak(_current.variant.jp, rate: rate);
    if (!ok && mounted) showSnack(context, '系统日语语音不可用，请检查设备是否安装日语语音包。');
  }

  Future<void> _startRecording() async {
    if (_busy) return;
    if (_listening) await _stopSpeech();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      bool allowed = true;
      try {
        allowed = await _recorder.hasPermission();
      } catch (_) {
        // Windows / some desktop platforms do not expose a permission check;
        // let start() surface the OS-level result instead.
        allowed = true;
      }
      if (!allowed) {
        setState(() {
          _error = '没有麦克风权限。请在系统设置中允许本应用使用麦克风，或继续文字/听音练习。';
          _busy = false;
        });
        return;
      }
      final dir = await getApplicationSupportDirectory();
      final recDir = Directory('${dir.path}${Platform.pathSeparator}recordings');
      await recDir.create(recursive: true);
      final path = '${recDir.path}${Platform.pathSeparator}take_${_current.scene.id}.m4a';
      final old = File(path);
      if (await old.exists()) await old.delete();
      await SpeechService.instance.stop();
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
        path: path,
      );
      _takePath = path;
      _hasTake = false;
      _playing = false;
      _elapsed = 0;
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsed++);
      });
      if (mounted) {
        setState(() {
          _recording = true;
          _busy = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '无法开始录音。请检查麦克风权限或设备是否支持录音。';
          _recording = false;
          _busy = false;
        });
      }
    }
  }

  Future<void> _stopRecording() async {
    if (_busy) return;
    setState(() => _busy = true);
    _timer?.cancel();
    _timer = null;
    try {
      final p = await _recorder.stop();
      if (mounted) {
        setState(() {
          _recording = false;
          _busy = false;
          if (p != null && File(p).existsSync()) {
            _takePath = p;
            _hasTake = true;
            _error = null;
          } else {
            _error = '没有保存到录音，请再试一次。';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _recording = false;
          _busy = false;
          _error = '录音停止失败，请重试。';
        });
      }
    }
  }

  Future<void> _playTake() async {
    final p = _takePath;
    if (p == null || !_hasTake) {
      showSnack(context, '还没有录音，先按录音按钮录一句。');
      return;
    }
    try {
      await SpeechService.instance.stop();
      await _player.stop();
      await _player.play(DeviceFileSource(p));
      if (mounted) setState(() => _playing = true);
    } catch (_) {
      if (mounted) setState(() => _error = '无法播放录音，请检查系统音频输出。');
    }
  }

  Future<bool> _ensureSpeech() async {
    if (_speechReady) return true;
    try {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'done' || status == 'notListening') {
            setState(() => _listening = false);
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            _listening = false;
            _speechError = true;
            _speechMessage = '语音识别错误：${error.errorMsg}';
          });
        },
      );
    } catch (_) {
      _speechReady = false;
    }
    if (!_speechReady && mounted) {
      setState(() {
        _speechError = true;
        _speechMessage = '当前设备没有可用的语音识别服务。可安装系统日语识别/语音包后重试；不影响听范例、录音回听与自评。';
      });
    }
    return _speechReady;
  }

  Future<void> _startSpeechCheck() async {
    if (_recording) {
      showSnack(context, '正在录音，先停止录音再开始识别检查。');
      return;
    }
    if (!await _ensureSpeech()) return;
    try {
      final locales = await _speech.locales();
      final japanese = locales.where((l) => l.localeId.toLowerCase().startsWith('ja')).toList();
      if (japanese.isEmpty) {
        if (mounted) {
          setState(() {
            _speechError = true;
            _speechMessage = '当前设备没有日语语音识别语言包。请在系统语音设置中添加日语后重试。';
          });
        }
        return;
      }
      await _speech.listen(
        onResult: (result) {
          final words = result.recognizedWords.trim();
          final score = words.isEmpty ? null : pronunciationSimilarity(_current.variant.jp, words);
          if (!mounted) return;
          setState(() {
            _recognized = words;
            _similarity = score;
            _speechError = false;
            _speechMessage = null;
          });
        },
        listenOptions: stt.SpeechListenOptions(
          localeId: japanese.first.localeId,
          listenFor: const Duration(seconds: 12),
          pauseFor: const Duration(seconds: 2),
          partialResults: true,
          cancelOnError: true,
        ),
      );
      if (mounted) {
        setState(() {
          _listening = true;
          _recognized = '';
          _similarity = null;
          _speechError = false;
          _speechMessage = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _listening = false;
          _speechError = true;
          _speechMessage = '无法启动语音识别。请检查麦克风权限、网络和系统语音识别设置。';
        });
      }
    }
  }

  Future<void> _stopSpeech() async {
    try {
      await _speech.stop();
    } catch (_) {}
    if (mounted) setState(() => _listening = false);
  }

  Future<void> _switchTo(int newIndex) async {
    if (_recording) {
      await _stopRecording();
    }
    if (_listening) await _stopSpeech();
    await _clearTake();
    if (!mounted) return;
    setState(() {
      _index = newIndex;
      _rating = widget.state.shadowingRating(_current.key);
      _error = null;
      _recognized = '';
      _similarity = null;
      _speechMessage = null;
      _speechError = false;
      _listening = false;
    });
  }

  String _fmt(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = _current;
    final v = item.variant;
    final savedRating = _rating;
    return Scaffold(
      appBar: AppBar(
        title: const Text('口语跟读'),
        actions: [
          IconButton(
            tooltip: _hideCn ? '显示中文' : '隐藏中文',
            onPressed: () => setState(() => _hideCn = !_hideCn),
            icon: Icon(_hideCn ? Icons.g_translate_rounded : Icons.translate_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Pill(item.scene.domainName, icon: Icons.menu_book_rounded),
                  Pill(item.scene.level, color: levelColor(item.scene.level)),
                  Pill(item.formal ? '礼貌/敬语路线' : '普通/随意路线', color: item.formal ? kTeal : kAmber),
                  Pill('自评 · 非自动评分', color: theme.colorScheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: item.formal ? kTeal.withValues(alpha: 0.07) : kAmber.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: (item.formal ? kTeal : kAmber).withValues(alpha: 0.28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${item.scene.title} · ${v.style}', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(v.context, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 14),
                    Text(v.jp, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700, height: 1.55)),
                    if (!_hideCn) ...[
                      const SizedBox(height: 6),
                      Text(v.cn, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () => _speak(),
                          icon: const Icon(Icons.volume_up_rounded, size: 19),
                          label: const Text('听范例'),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => _speak(rate: 0.32),
                          icon: const Icon(Icons.slow_motion_video_rounded, size: 18),
                          label: const Text('慢速'),
                        ),
                        const Spacer(),
                        Text('${_index + 1}/${_items.length}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('跟读练习', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(width: 8),
                        if (_recording)
                          Pill('录音中 ${_fmt(_elapsed)}', color: Colors.redAccent, icon: Icons.fiber_manual_record_rounded)
                        else if (_hasTake)
                          const Pill('已有录音', icon: Icons.graphic_eq_rounded),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(_recording ? '正在录音：先说完整句，再按停止。' : '先听范例，再录下自己的声音，回听后给自己的表现打分。',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (!_recording)
                          FilledButton.icon(
                            onPressed: _busy ? null : _startRecording,
                            icon: const Icon(Icons.mic_rounded),
                            label: const Text('开始录音'),
                          )
                        else
                          FilledButton.icon(
                            onPressed: _busy ? null : _stopRecording,
                            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                            icon: const Icon(Icons.stop_rounded),
                            label: const Text('停止录音'),
                          ),
                        OutlinedButton.icon(
                          onPressed: _hasTake && !_recording ? _playTake : null,
                          icon: Icon(_playing ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded),
                          label: Text(_playing ? '正在播放我的录音' : '回听我的录音'),
                        ),
                      ],
                    ),
                    if (_hasTake && !_recording) ...[
                      const SizedBox(height: 8),
                      Text('录音时长约 ${_fmt(_elapsed)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                NoticeBanner(_error!, warn: true),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.record_voice_over_outlined, size: 19, color: kTeal),
                        const SizedBox(width: 7),
                        Expanded(child: Text('语音识别检查（实验）', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
                        if (_similarity != null)
                          Pill('字面相似度 ${(_similarity! * 100).round()}%', color: _similarity! >= 0.8 ? kTeal : kAmber),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('识别出的话会与当前参考句做字面相似度比对，仅供自查；它不是声学或音素级发音评分。需要设备提供日语语音识别。',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _recording
                              ? null
                              : () async {
                                  if (_listening) {
                                    await _stopSpeech();
                                  } else {
                                    await _startSpeechCheck();
                                  }
                                },
                          icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_none_rounded),
                          label: Text(_listening ? '停止识别' : '开始识别'),
                        ),
                        if (_recognized.isNotEmpty)
                          Pill('已识别 ${_recognized.runes.length} 字', color: theme.colorScheme.onSurfaceVariant),
                      ],
                    ),
                    if (_recognized.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text('识别结果', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 3),
                      Text(_recognized, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.45)),
                      if (_similarity != null) ...[
                        const SizedBox(height: 4),
                        Text(similarityFeedback(_similarity!),
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4)),
                      ],
                    ],
                    if (_speechMessage != null) ...[
                      const SizedBox(height: 10),
                      NoticeBanner(_speechMessage!, warn: _speechError),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.fact_check_outlined, size: 19, color: kTeal),
                        const SizedBox(width: 7),
                        Text('回听后自评', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                        const Spacer(),
                        if (savedRating != null) Pill('已记录', color: kTeal),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('这项自评只保存在本机，用于回看练习记录；不会自动判断发音是否标准。', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _rateChip('跟不上', 0, savedRating),
                        _rateChip('有点卡', 1, savedRating),
                        _rateChip('比较顺', 2, savedRating),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _index > 0 ? () => _switchTo(_index - 1) : null,
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('上一句'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _index + 1 < _items.length ? () => _switchTo(_index + 1) : null,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('下一句'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const NoticeBanner('隐私说明：录音只写入应用临时目录，离开本页会删除，不进入学习备份，也不会上传。三档自评是主观自评；语音识别检查仅做字面相似度比对，不是音素级发音评分，识别结果也不会写入学习记录。'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rateChip(String label, int value, int? saved) {
    final selected = saved == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        widget.state.rateShadowing(_current.key, value);
        setState(() => _rating = value);
      },
    );
  }
}
