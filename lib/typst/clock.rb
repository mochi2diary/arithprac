# frozen_string_literal: true

# Typst 生成: 時計盤・時計解答欄のレイアウト定義。

# dial: 文字盤に書く数字の配列(1〜12 の一部)。ステージにより数字を減らす。
def typ_clock_face_defs(dial = CLOCK_DIALS[DEFAULT_CLOCK_DIAL])
  <<~TYP

    #let secred = rgb("#{CLOCK_SEC_COLOR}")  // 秒針の色

    // --- 時計盤(長針・短針は黒。秒針は赤で、sechand が真のときのみ描く)---
    #let clock(hour, minute, second: 0, sechand: false, size: 6cm, ink: black) = {
      let r = size / 2   // 半径
      let cx = r         // 中心 x
      let cy = r         // 中心 y

      // 12 時方向を基準に、時計回り ang・中心からの距離 rad の点を返す
      let pt(ang, rad) = (cx + rad * calc.sin(ang), cy - rad * calc.cos(ang))

      box(width: size, height: size, {
        // 外周の円
        let sw = 0.03 * r
        place(dx: sw / 2, dy: sw / 2, circle(radius: r - sw / 2, stroke: sw + ink))

        // 目盛り(分 = 細・時 = 太)
        for i in range(60) {
          let ang = i * 6deg
          let is-hour = calc.rem(i, 5) == 0
          let len = if is-hour { 0.12 * r } else { 0.06 * r }
          let tw  = if is-hour { 0.03 * r } else { 0.015 * r }
          place(line(start: pt(ang, r - 0.05 * r), end: pt(ang, r - 0.05 * r - len),
                     stroke: tw + ink))
        }

        // 文字盤の数字(書く数字はステージごとに決まる)
        let nr = 0.67 * r     // 数字を置く円の半径
        let cell = 0.32 * r   // 数字用セルの一辺
        for n in #{dial.empty? ? '()' : "(#{dial.join(', ')},)"} {  // 空なら数字を書かない
          let p = pt(n * 30deg, nr)
          place(dx: p.at(0) - cell / 2, dy: p.at(1) - cell / 2,
            box(width: cell, height: cell,
              align(center + horizon,
                text(font: "#{body_font}", size: 0.20 * r, fill: ink)[#n])))
        }

        // 短針・長針(学習用に、中心から先端までで尾は出さない)。
        // 角度は実際の時計と同じく、短針は「ふん」「びょう」、長針は「びょう」の分も進める。
        let hand(ang, len, tw) = place(line(start: (cx, cy), end: pt(ang, len),
          stroke: (paint: ink, thickness: tw, cap: "round")))
        let hm = calc.rem(hour, 12)
        hand((hm + minute / 60 + second / 3600) * 30deg, 0.52 * r, 0.055 * r)  // 短針: 太く短い
        hand((minute + second / 60) * 6deg, 0.80 * r, 0.035 * r)               // 長針: 細く長い

        // 中心の軸
        let dot = 0.05 * r
        place(dx: cx - dot, dy: cy - dot, circle(radius: dot, fill: ink))

        // 秒針: 3 本の中で最も細く最も長く(目盛りの輪の中まで届く)、反対側に尾を出す。
        // 白黒印刷でも、この形で他の針と区別できるようにする。
        if sechand {
          let sa = second * 6deg
          place(line(start: pt(sa + 180deg, 0.22 * r), end: pt(sa, 0.92 * r),
            stroke: (paint: secred, thickness: 0.014 * r, cap: "round")))
          let cap = 0.032 * r
          place(dx: cx - cap, dy: cy - cap, circle(radius: cap, fill: secred))
        }
      })
    }
  TYP
end

# 解答欄(角丸四角)の中の字。置き方が言語で異なるため定義を分ける。
# 幅は時計盤(直径 d)より左右 ansboxover ずつ広く、高さは h。
def typ_clockans_def
  lang == :en ? typ_clockans_en : typ_clockans_ja
end

# 日本語: 単位「じ」「ふん」を置く。
# 「ふん」は右端が角丸の始まり(右端 - 半径)より fundx 右、「じ」は右端が
# 解答欄の中央より jidx 左に来るように置く。どちらも下端は解答欄の下端から unitgap 上。
# showmin が偽のパターン(「ふん」を問わない)は「ふん」を出さず、
# 「じ」を「ふん」の位置(角丸の始まり。fundx のずらしはしない)に置く。
# 秒針のあるパターン(showsec)は 2 段の欄とし、上段に「じ」「ふん」を
# 上と同じ左右の位置に、下段に「びょう」を「ふん」と右端をそろえて置く。
# どちらも下端は各段の下端から rowgap 上。段の境には点線を引く。
# 0 びょう に固定のパターン(secgiven)は、「びょう」の左に 0 を印字しておく
# (右端は「びょう」の左端から givendx 左、下端は「びょう」と同じ)。
def typ_clockans_ja
  c = CLOCK_LAYOUT
  <<~TYP.chomp
    #let fundx = #{c[:fun_dx]}mm  // 「ふん」の右端を角丸の始まりから右へずらす量
    #let jidx  = #{c[:ji_dx]}mm  // 「じ」の右端を解答欄の中央から左へずらす量
    #let rowgap = #{c[:row_gap]}mm  // 2 段の欄で、各段の下端から字の下端までの距離
    #let sepin  = #{c[:sep_in]}mm  // 2 段の境の点線を左右の端から内側へ縮める量
    #let sepline = (paint: luma(#{c[:sep_luma]}), thickness: #{c[:sep_thk]}pt, dash: "dotted")
    #let givenfs = #{c[:given_fs]}pt  // 「びょう」に印字しておく 0 の文字サイズ
    #let givendx = #{c[:given_dx]}mm  // 印字する 0 の右端と「びょう」の左端のあいだ

    #let clockans(d, h, it) = {
      let w = d + 2 * ansboxover
      // 字を、右端が rx、下端が解答欄の下端から by 上になるように置く(右揃えの箱の幅で表す)。
      let unit(rx, by, s) = place(bottom + left, dy: -by,
        box(width: rx, align(right)[#text(size: unitfs)[#s]]))
      box(width: w, height: h, stroke: ansboxthk, radius: ansboxr, {
        if it.showsec {
          let up = h / 2 + rowgap   // 上段の字の下端
          unit(w / 2 - jidx, up)[#{t(:clock_hour_unit)}]
          unit(w - ansboxr + fundx, up)[#{t(:clock_min_unit)}]
          unit(w - ansboxr + fundx, rowgap)[#{t(:clock_sec_unit)}]
          place(dx: sepin, dy: h / 2, line(length: w - 2 * sepin, stroke: sepline))
          if it.secgiven {
            context {
              let sw = measure(text(size: unitfs)[#{t(:clock_sec_unit)}]).width
              place(bottom + left, dy: -rowgap,
                box(width: w - ansboxr + fundx - sw - givendx,
                  align(right)[#text(size: givenfs)[#{t(:clock_s0)}]]))
            }
          }
        } else {
          let jiw = if it.showmin { w / 2 - jidx } else { w - ansboxr }
          unit(jiw, unitgap)[#{t(:clock_hour_unit)}]
          if it.showmin { unit(w - ansboxr + fundx, unitgap)[#{t(:clock_min_unit)}] }
        }
      })
    }
  TYP
end

# 英語: 単位は書かず、「It is」(左)と「．」(右)のあいだに下線を 1 本引く。
# 解答は「three fifteen」のように英単語で書くため、「ふん」の有無で置き方を変えない。
# 枠(角丸四角)は描かないが、占める幅と高さは日本語と同じにする。文字の左右の位置も
# 日本語と同じ基準(角丸の終わり / 始まり)から測るため、ansboxr は位置の基準として残す。
# 「It is」は左端が角丸の終わり(直線の始まり)より itisdx 左、「．」は右端が
# 角丸の始まりより perioddx 右。どちらも下端は解答欄の下端から unitgap 上。
# 下線は文字と同じ下端の高さに、「It is」の右端と「．」の左端から linegap ずつ空けて引く。
# 全体(「It is」・下線・「．」)は、日本語の「じ」「ふん」の位置より enlift 上に置く。
# 秒針のあるパターン(sechand)は時刻をデジタル表記で書くため、「It is」「．」を置かず、
# 同じ左右の端(「It is」の左端〜「．」の右端)のあいだを、長さの等しい 3 本の下線と
# 全角コロンで埋める。0 びょう に固定のパターン(secgiven)は、3 本目の下線の上に
# 最初から 00 を印字しておく(左右中央、下端は下線から givenlift 上)。
# 全角コロンは単独で置くと Typst が行頭・行末の約物として半角幅に詰め、字が片側に
# 寄るため、前後に Word Joiner を置いて全角幅のまま左右中央に置く。
def typ_clockans_en
  c = CLOCK_LAYOUT
  <<~TYP.chomp
    #let itisdx   = #{c[:itis_dx]}mm  // 「It is」の左端を角丸の終わりから左へずらす量
    #let perioddx = #{c[:period_dx]}mm  // 「．」の右端を角丸の始まりから右へずらす量
    #let periodfs = #{c[:period_fs]}pt  // 「．」の文字サイズ(全角。見やすさのため大きめ)
    #let linegap  = #{c[:line_gap]}mm  // 下線の両端と「It is」「．」のあいだの空き
    #let enlift   = #{c[:en_lift]}mm  // 「It is」・下線・「．」の全体を上へずらす量
    #let enbase   = unitgap + enlift  // 解答欄の下端から、字と下線の下端までの距離
    #let colonfs  = #{c[:colon_fs]}pt  // 下線を区切る全角コロンの文字サイズ
    #let givenfs  = #{c[:given_fs]}pt  // 秒の下線に印字しておく 00 の文字サイズ
    #let givenlift = #{c[:given_lift]}mm  // 印字する 00 の下端を下線から上げる量

    // デジタル表記の記入欄。下線 n 本を全角コロンで区切って、x0〜x1 に並べる。
    // given が空でなければ、最後の下線の上にその字を印字しておく。
    #let digitalans(w, h, n, given) = box(width: w, height: h, context {
      let colon = text(size: colonfs)[#sym.wj#{t(:clock_colon)}#sym.wj]
      let cw = measure(colon).width
      let x0 = ansboxr - itisdx
      let x1 = w - ansboxr + perioddx
      let len = (x1 - x0 - (n - 1) * (cw + 2 * linegap)) / n
      for i in range(n) {
        let x = x0 + i * (len + cw + 2 * linegap)
        place(bottom + left, dx: x, dy: -enbase, line(length: len, stroke: ansboxthk))
        if i < n - 1 { place(bottom + left, dx: x + len + linegap, dy: -enbase, colon) }
      }
      if given != "" {
        let x = x0 + (n - 1) * (len + cw + 2 * linegap)
        place(bottom + left, dx: x, dy: -(enbase + givenlift),
          box(width: len, align(center)[#text(size: givenfs)[#given]]))
      }
    })

    #let clockans(d, h, it) = {
      let w = d + 2 * ansboxover
      if it.sechand { return digitalans(w, h, 3, if it.secgiven { "#{t(:clock_s0)}" } else { "" }) }
      let itis = text(size: unitfs)[#{t(:clock_itis)}]
      let period = text(size: periodfs)[#{t(:clock_period)}]
      box(width: w, height: h, {
        place(bottom + left, dx: ansboxr - itisdx, dy: -enbase, itis)
        // 「．」の右端の位置は、右揃えの箱の幅で表す。
        place(bottom + left, dy: -enbase,
          box(width: w - ansboxr + perioddx, align(right)[#period]))
        // 記入欄の下線。両端は文字の幅を測って決める。
        context {
          let x1 = ansboxr - itisdx + measure(itis).width + linegap
          let x2 = w - ansboxr + perioddx - measure(period).width - linegap
          place(bottom + left, dx: x1, dy: -enbase, line(length: x2 - x1, stroke: ansboxthk))
        }
      })
    }
  TYP
end

# 「びょう」を問う問題の解答欄を 2 段にする言語か(デジタル表記で書く言語は 1 行)。
def clock_tall_box?
  !t(:clock_digital)
end

# 問題(時計・よみ)の定義。1 リージョンに 時計盤(上)と解答欄(下)を置く。
# 時計盤の直径はリージョンに収まる最大値(上限 clockdiam)を Typst 側で決める
# (リージョンの大きさは --num と見出しの高さで変わるため)。
# tall: 2 段の解答欄(日本語で「びょう」を問う問題)があるか。時計盤の直径は、紙面の中で
# 最も高い解答欄に合わせて決める(問題ごとに欄の高さが違っても時計盤の大きさをそろえる)。
def typ_clock_defs(tall = false)
  c = CLOCK_LAYOUT
  <<~TYP

    // --- 寸法(時計・よみ) ---
    #let clockdiam = #{c[:diam]}mm    // 時計盤の直径(リージョンに入らなければ縮める)
    #let ansboxh   = #{c[:boxh]}mm    // 解答欄の高さ
    #let ansboxh2  = #{c[:boxh2]}mm    // 同・「びょう」を問うとき(2 段)の高さ
    #let ansboxhmax = #{tall ? c[:boxh2] : c[:boxh]}mm  // この紙面で最も高い解答欄
    // 「びょう」を問うとき 2 段の欄にするか(日本語のみ。英語はデジタル表記で 1 行に収まる)。
    #let tallbox = #{clock_tall_box?}
    #let ansboxover = #{c[:boxover]}mm  // 解答欄が時計盤からはみ出す幅(左右それぞれ)
    #let ansboxr   = #{c[:boxr]}mm     // 解答欄の角丸の半径
    #let ansboxthk = #{c[:boxthk]}pt   // 解答欄の線の太さ
    #let clockgap  = #{c[:gap]}mm     // 時計盤と解答欄のあいだの空き
    #let unitfs    = #{c[:unitfs]}pt   // 解答欄の中の字(「じ」「ふん」/「It is」)の文字サイズ
    #let unitgap   = #{c[:unitgap]}mm     // 解答欄の下端から中の字の下端までの距離
    #let rpadx     = #{c[:rpad_x]}mm     // リージョン内の左右の余白
    #let rpady     = #{c[:rpad_y]}mm     // 同・上下の余白
    #let numfs     = 12pt   // 問題番号(丸数字)のフォントサイズ

    #{typ_clockans_def}

    // 1 リージョン(1 問分)。時計盤は上、解答欄は下、どちらも左右中央に置く。
    // 番号は左上(place なので配置に影響しない。時計盤は丸いので重ならない)。
    // 大きさは layout でリージョンの実寸を測って決める。時計盤は clockdiam を
    // 上限にリージョンいっぱいまで大きくし、解答欄の高さは ansboxh を上限に
    // 時計盤の直径以下に抑える(リージョンが小さいときに解答欄だけが残らないように)。
    // 直径は紙面で最も高い解答欄(ansboxhmax)を基準に決め、全問でそろえる。
    // 解答欄は下端をそろえて置くため、高さの違う欄が並んでも時計盤の位置は変わらない。
    #let region(it) = block(width: 100%, height: 100%, inset: (x: rpadx, y: rpady), {
      place(top + left, text(size: numfs)[#it.n])
      layout(sz => {
        let avail = sz.height - clockgap   // 時計盤と解答欄で分け合う高さ
        // 解答欄が ansboxhmax に届かない(= 直径と同じ高さになる)なら avail の半分。
        let dmax = if avail / 2 <= ansboxhmax { avail / 2 } else { avail - ansboxhmax }
        // 幅は解答欄(直径 + 左右のはみ出し)がリージョンに収まる範囲まで。
        let d = calc.min(clockdiam, sz.width - 2 * ansboxover, dmax)
        let bh = if it.showsec and tallbox { ansboxh2 } else { ansboxh }
        grid(columns: (100%), rows: (auto, 1fr, auto), align: center,
          stroke: none, inset: 0pt,
          clock(it.h, it.m, second: it.s, sechand: it.sechand, size: d), [],
          clockans(d, calc.min(bh, d), it))
      })
    })
  TYP
end

# リージョン割り(筆算・時計で共通)。見出し以降の残り領域を num 個のリージョンに
# 等分割し、1 リージョンに 1 問を置く。1 問の中身は呼び出し側が region で定義する。
