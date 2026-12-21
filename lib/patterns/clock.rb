# frozen_string_literal: true

# 時計パターン(よみ P4-1)と def_clock_pattern / clock_answer。

# --- 時計-よみ(P4-1-x)---
# 時計(よみ)は a を「じ」(0..11)、b を「ふん」(0..59)、s を「びょう」(0..59)として扱う。
# パターンの属性:
#   minute   : 偽なら「ふん」を問わない(P4-1-1。解答欄にも「ふん」を出さない)。
#   sec_hand : 真なら秒針を描く(P4-1-5 / P4-1-6)。解答欄に「びょう」の欄を設け、
#              英語の解答はデジタル表記になる。
#   second   : 真なら「びょう」を問う(P4-1-6)。偽で秒針のあるパターン(P4-1-5)は
#              0 びょう に固定し、解答欄の「びょう」には最初から 0(英語は 00)を印字する。

# パターンごとの「ふん」の候補。
CLOCK_MINUTES = {
  'P4-1-1' => [0],
  'P4-1-2' => [15, 30, 45],
  'P4-1-3' => [5, 10, 20, 25, 35, 40, 50, 55],
  'P4-1-4' => (1..59).reject { |m| (m % 5).zero? }.freeze,
  'P4-1-5' => (1..59).to_a.freeze,
  'P4-1-6' => (0..59).to_a.freeze
}.freeze

# パターンごとの「びょう」の候補(秒針の無いパターンは 0 のみ)。
CLOCK_SECONDS = Hash.new([0].freeze).merge(
  'P4-1-6' => (1..59).to_a.freeze
).freeze

# 時計(よみ)のパターンを定義する。生成 proc は [じ, ふん, びょう] を返す。
def def_clock_pattern(id, minute: true, sec_hand: false, second: false)
  mins = CLOCK_MINUTES[id.upcase]
  secs = CLOCK_SECONDS[id.upcase]
  def_pattern(id, :read, minute: minute, sec_hand: sec_hand, second: second) do
    [rand(12), mins.sample, secs.sample]
  end
end

def_clock_pattern('P4-1-1', minute: false)
def_clock_pattern('P4-1-2')
def_clock_pattern('P4-1-3')
def_clock_pattern('P4-1-4')
def_clock_pattern('P4-1-5', sec_hand: true)
def_clock_pattern('P4-1-6', sec_hand: true, second: true)

# 時計(よみ)の解答。「じ」「ふん」の書き方と 0 時の扱いは言語ごとに異なる
# (日本語は「0 じ(12 じ)」と併記、英語は 12 とのみ書く)ため TEXTS 側で決める。
# 戻り値は文字列。ただし 1 行に収まらない答え(日本語で秒針のあるもの)は
# 解答ページで 2 行に分けて書くため、行の配列 [じ・ふん, びょう] を返す。
def clock_answer(hour, minute, second, pat)
  return clock_digital(hour, minute, second) if pat[:sec_hand] && t(:clock_digital)

  h = hour.zero? ? t(:clock_h0) : t(:clock_h, h: clock_num(hour))
  return t(:clock_only, h: h) unless pat[:minute]

  hm = t(:clock_hm, h: h, m: clock_min_num(minute))
  pat[:sec_hand] ? [hm, t(:clock_s, s: clock_num(second))] : hm
end

# デジタル表記の解答(英語の秒針のあるパターン)。時は先頭に 0 を付けず、分・秒は
# 2 桁で書く。0 時は 12 と書く(例: 12:05:07、3:00:15、3:47:00)。
def clock_digital(hour, minute, second)
  h = hour.zero? ? 12 : hour
  t(:clock_dhms, h: h, m: format('%02d', minute), s: format('%02d', second))
end
