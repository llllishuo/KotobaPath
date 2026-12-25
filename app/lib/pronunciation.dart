// 口语识别结果的字面相似度（不是声学/音素级发音评分）
import 'exercises.dart';

double textSimilarity(String target, String recognized) {
  final a = normalizeAnswer(target);
  final b = normalizeAnswer(recognized);
  if (a.isEmpty || b.isEmpty) return 0;
  final ar = a.runes.toList();
  final br = b.runes.toList();
  final dp = List<int>.generate(br.length + 1, (i) => i);
  for (var i = 1; i <= ar.length; i++) {
    var prev = dp[0];
    dp[0] = i;
    for (var j = 1; j <= br.length; j++) {
      final tmp = dp[j];
      final cost = ar[i - 1] == br[j - 1] ? 0 : 1;
      dp[j] = [dp[j] + 1, dp[j - 1] + 1, prev + cost].reduce((x, y) => x < y ? x : y);
      prev = tmp;
    }
  }
  final distance = dp[br.length];
  final longest = ar.length > br.length ? ar.length : br.length;
  return ((1 - distance / longest) * 1000).round() / 1000;
}

/// 语音识别的字面匹配度；不是发音评分。
double pronunciationSimilarity(String target, String recognized) => textSimilarity(target, recognized);

String similarityFeedback(double score) {
  if (score >= 0.8) return '识别文本与参考句高度接近。';
  if (score >= 0.5) return '识别文本部分接近，可能漏词或使用了同音写法。';
  return '识别文本与参考句差异较大，可再听一遍并放慢语速。';
}
