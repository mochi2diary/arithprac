# frozen_string_literal: true

# Typst 生成: 解答ページのレイアウト定義。

# two_line: 2 行に分けて書く答え(日本語で「びょう」を問う時計の問題)があるか。
# あれば、1 問の中の行間を詰め、問題と問題のあいだを空けて、2 行目がどの問題の
# 答えかを取り違えないようにする(無ければ従来と同じ組み方)。
def typ_answer_defs(scale, form, two_line = false)
  <<~TYP

    // 解答 1 問分(番号・答えの 2 セル)。番号は左揃え、答えは右揃え。
    // これにより「枠左線↔番号」「点線↔右番号」「右答え↔枠右線」の隙間が
    // すべて等しく(#anspad + セル内側 2pt)なる。
    #{two_line ? typ_anscell_two_line : typ_anscell_one_line}

    // 解答セルの列幅(複数の回を横に並べるため詰めている)。
    #let ansnumw = #{ans_num_width(form)}mm   // 番号(丸数字)の欄幅
    #let answ    = #{ans_width(scale, form)}mm  // 答えの欄幅

    // 解答の 1 列。番号(左揃え)・答え(右揃え)。
    #let ansminicol(items) = table(
      columns: (ansnumw, answ), stroke: none, inset: (x: 2pt, y: 1pt),#{two_line ? "\n  row-gutter: 3pt," : ''}
      ..items.map(it => anscell(it)).flatten())

    // 枠線・点線と数字の共通すき間。左右の外側と中央の点線まわりで同じ幅にする。
    #let anspad = 2mm

    // 解答 1 ブロック(第N回)。問題と同様に 前半 / 後半 の縦 2 列で表示。
    // 1 列レイアウトの暗算と時計は leftn が全問数になるため、後半の列と
    // 区切りの点線を出さずに 1 列で表示する。
    // ブロック幅は内容に合わせて縮める(右側の余白を作らない)。
    #let ansblock(title, items, leftn) = block(inset: (x: anspad, y: 6pt), radius: 2pt,
      stroke: 0.5pt, breakable: false, [
        #text(weight: "bold", size: 11pt)[#title]
        #v(3pt)
        #if leftn >= items.len() [
          #ansminicol(items)
        ] else [
          #grid(columns: (auto, anspad, anspad, auto), align: top,
            grid.vline(x: 2, stroke: (paint: luma(140), thickness: 0.6pt, dash: "dotted")),
            ansminicol(items.slice(0, leftn)), [], [], ansminicol(items.slice(leftn)))
        ]
      ])
  TYP
end

# 問題ページ(A4 横。2 回分ずつ)。
#   暗算(2 列): 前半 ln 問を左、残りを右に並べる。
#   暗算(1 列)・筆算・時計: 1 回分をそのまま渡す。

# 1 問分の解答セル(従来の 1 行の答え)。
def typ_anscell_one_line
  <<~TYP.chomp
    #let anscell(it) = (
      align(left)[#text(size: ansfs)[#it.n]],
      align(right)[#text(size: ansfs)[#it.p]],
    )
  TYP
end

# 1 問分の解答セル(2 行に分けて書く答えがある紙面)。2 行目(q)は右揃えのまま
# 1 行目の下に置き、1 問の中の行間は詰める。番号は 1 行目の高さにそろえる。
def typ_anscell_two_line
  <<~'TYP'.chomp
    #let anscell(it) = (
      align(left + top)[#text(size: ansfs)[#it.n]],
      align(right)[
        #set par(leading: 0.3em)
        #text(size: ansfs)[#it.p#if it.q != "" [ \ #it.q]]
      ],
    )
  TYP
end
