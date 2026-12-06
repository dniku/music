\version "2.24.0"
\language "nederlands"
\include "piano-roll-lyrics.ily"

#(set-global-staff-size 16)
\paper {
  #(set-paper-size "a4")
  top-margin = 12\mm
  bottom-margin = 12\mm
  left-margin = 13\mm
  right-margin = 13\mm
  ragged-last-bottom = ##t
}
leftColor = #(rgb-color 0 0.43 0.17)

\header {
  title = "Lost in Space"
  composer = "Avantasia"
  subtitle = "Клавишные партии · ручное снятие"
  subsubtitle = \markup \line {
    \with-color #red "Красные цифры — правая,"
    \with-color #leftColor "зелёные — левая;"
    "skip — не играть. Время ведёт в клип."
  }
  tagline = ##f
}

global = { \numericTimeSignature \time 4/4 \key d \major }
tempoBpm = 122

% The stereo comparison places the downbeat of printed bar 1 at 0.315 s.
#(define (video-bar-number bar measure-position alternative context)
   (let* ((time (+ 315/1000 (* (- bar 1) 4 (/ 60 tempoBpm))))
          (cs (round (* 100 time))))
     (make-with-url-markup
      (format #f "https://www.youtube.com/watch?v=o26SlmROH5Q&t=~ds" (floor time))
      (format #f "~d  ·  ~d:~2,'0d.~2,'0d" bar
              (quotient cs 6000) (modulo (quotient cs 100) 60) (modulo cs 100)))))

% Annotations belong to a phrase, not to the staff: some tracks switch hands.
leftHand = { \override Fingering.color = #leftColor }
rightHand = { \override Fingering.color = #red }

piano = \fixed c' {
  \leftHand r8 e-4 d'-1 e-4 cis'-1 e-4 a-2 d-5 |
  g,8-5 d-3 d'-1 d-3 cis'-1 d-4 a-2 fis-3 | b,4-1 r4 r2 | R1 |
  \rightHand r8 e-1 d'-5 e-1 cis'-4 e-1 a-3 d-1 |
  \leftHand g,8-5 d-3 d'-1 d-3 cis'-1 d-4 a-2 d-4 | d,4-5 r4 r2 |
  R1*95 \barNumberCheck #103
}

pulseR = \fixed c' { fis4-1-. d'-5-. cis'-4-. a-2-. | }
pulseL = \fixed c' { fis4-5-. d'-1-. cis'-2-. a-3-. | }
turnHigh = \fixed c' { e'4.-1 f'4.-2 c''4-5~ | c''8-5 f'4.-2 e'4-1 f'-2 | }
turnLow = \fixed c' { e'4.-2 f'4.-3 c'4-1~ | c'8-1 f'4.-3 e'4-2 f'-3 | }

synth = \fixed c' {
  \rightHand R1 | r4 d''4-5 cis''-4 a'8-2 r | r8 fis'-2-. a'-4 fis'-2-. r fis'-2-. a'-4 fis'-2-. |
  R1*2 | r4 d''8-5 r cis''-4 r a'-3 d'-1 | d''8-5 r a'-3 d'-1 cis''-4 r r4 |
  R1*11 \barNumberCheck #19
  \repeat unfold 5 { \pulseR }
  fis8-1 r d'4-5~ <cis'-4~ d'-5~>4 <a-2 cis'-4 d'-5>4 |
  \leftHand fis16-2 r8. r4 r2 | R1*3 |
  \barNumberCheck #29
  \rightHand e'4.-1 f'4.-2 d''4-5~ | d''8-5 f'2.-2 r8 | R1*6 |
  e'4.-1 f'4.-2 d''4-5~ | d''8-5 f'2-2~ f'8-2 r4 | R1*8 |
  \barNumberCheck #47
  r4 d'8-5 r cis'-4 r a-2 r | \repeat unfold 5 { \pulseR }
  \leftHand \repeat unfold 3 { \pulseL }
  fis8-5 r d'4-1~ <cis'-2~ d'-1~>4 <a-3~ cis'-2~ d'-1~>4 |
  <fis-5 a-3 cis'-2 d'-1>8 r r4 r2 | R1*3 |
  \barNumberCheck #61
  \rightHand e'4.-1 f'4.-2 d''4-5 | f'2.-2~ f'8-2 r8 | R1*6 |
  e'4.-1 f'4.-2 d''4-5~ | d''8-5 f'2..-2 | d'8-1 r r4 r2 | R1 |
  \barNumberCheck #73
  \turnHigh \turnLow \turnHigh \turnLow
  e'4.-1 f'4.-2 c''4-5 | r8 f'4-2 r8 e'4-1 f'-2 |
  R1*10 \barNumberCheck #93
  fis'4.-2 g'4.-3 d''4-5~ | d''8-5 g'4.-3 r2 | R1*6 |
  fis'4.-2 g'4.-3 d''4-5~ | d''8-5 g'2-3 r8 r4 | \barNumberCheck #103
}

violas = \fixed c' {
  \clef bass
  R1 | r4 d4^\markup \italic "skip" ~ <cis~ d>4 <a,~ cis>8 a,8 |
  \leftHand fis,1-4~ | fis,8-4~ <fis,-4 b,-1>2.. | <e,-5 a,-2>1 |
  <d,~ g,>1^\markup \italic "skip" | <d,-5~ fis,-3~>1 | <d,-5 fis,-3>4 r4 r2 |
  R1*3 \barNumberCheck #12
  r4 d4-1~ <cis-2~ d-1>8 cis8-2~ <a,-4~ cis-2>8 a,8-4 |
  e,1-4 | g,1-2 | <d,-5 fis,-3>1~ | <d,-5 fis,-3>1 | R1*8 |
  \barNumberCheck #25
  \clef treble \rightHand d''4.-5 r8 r2 | R1*3 |
  e'4.-1 f'4.-2 \leftHand c''4-1~ | c''8-1 \rightHand f'4.-2 r2 | R1*2 |
  d''4.-5 r8 r2 | R1*3 |
  e'4.-1 f'4.-2 \leftHand c''4-1~ | c''8-1 \rightHand f'4.-2 \leftHand e'2-1 |
  d'4.-2 r8 r2 | R1*11 |
  \barNumberCheck #51
  cis1-2 | d1-1 | \rightHand <a'-1 cis''-4>1~ | <a'-1 cis''-4 d''-5>1 | a'1-1 | R1 |
  d''4.-5 r8 r2 | R1*7 | d''4.-5 r8 r2 | R1*12 |
  \barNumberCheck #78
  r8 f'4.-2 e'4-1 \leftHand c'4-1 |
  e4.-4 <f-3~ g-2>8 f4-3 e4-4~ |
  e8-4 f4.-3 \rightHand e'8.-2 \leftHand c'16-1 c'4-1 |
  \rightHand e'4.-1 f'4-2~ f'16-2 c''16-5~ c''4-5~ | c''4-5 r4 r2 |
  r2 bes,2-1 | e2-2 f2-3 | r2 <bes,-\tweak color #leftColor -2 c'-3>2 | e'2-2 f'4-3 r4 |
  R1*16 \barNumberCheck #103
}

solo = \fixed c' {
  \leftHand R1*84 | \tuplet 3/2 { d8-1 bes,-3 c-2 } \tuplet 3/2 { d8-1 bes,-2 f,-5 } r2 |
  R1*17 \barNumberCheck #103
}

% Start each verse, chorus and bridge on a new system with its video timestamp.
lineBreaks = {
  \autoLineBreaksOff
  s1*4 \break s1*3 \break s1*11 \break s1*6 \break
  s1*8 \break s1*7 \break s1*10 \break s1*7 \break
  s1*8 \break s1*8 \break s1*4 \break s1*6 \break
  s1*6 \break s1*6 \break s1*8 \bar "|."
}

registrations = {
  \mark \markup \box "A"
  s1*8 \mark \markup \box "B"
  s1*44 \mark \markup \box "C"
  s1*5 \mark \markup \box "B"
  s1*25 \mark \markup \box "D"
  s1*4 \mark \markup \box "B"
}

% Section starts in the official clip; verse labels mark the bar of the vocal pickup.
sectionAt = #(define-music-function (bar label) (integer? string?)
  #{ \barNumberCheck #bar \sectionLabel \markup \small \bold #label #})

songForm = {
         \sectionAt 1 "Вступление"
  s1*7   \sectionAt 8 "Куплет 1 (затакт)"
  s1*17  \sectionAt 25 "Припев 1"
  s1*15  \sectionAt 40 "Куплет 2 (затакт)"
  s1*17  \sectionAt 57 "Припев 2"
  s1*16  \sectionAt 73 "Бридж"
  s1*10  \sectionAt 83 "Проигрыш"
  s1*4   \sectionAt 87 "Вход вокала"
  s1*2   \sectionAt 89 "Финальный припев"
  s1*14  \barNumberCheck #103
  \textEndMark \markup \small \italic "Далее — кода без выписанных клавишных"
}

parts = \new StaffGroup <<
  \new Staff = "synth" \with {
    instrumentName = "Synth" shortInstrumentName = "Synth" midiInstrument = "lead 2 (sawtooth)"
  } { \global \tempo 4 = #tempoBpm << \synth \tag #'print << \lineBreaks \registrations \songForm >> >> }
  \new Staff = "solo" \with {
    instrumentName = "Synth solo" shortInstrumentName = "Synth solo" midiInstrument = "lead 2 (sawtooth)"
  } { \global \solo }
  \new Staff = "violas" \with {
    instrumentName = "Violas" shortInstrumentName = "Violas" midiInstrument = "viola"
  } { \global \violas }
  \new Staff = "piano" \with {
    instrumentName = "Piano" shortInstrumentName = "Piano" midiInstrument = "acoustic grand"
  } { \global \piano }
>>

\markup \small \column {
  \line { \bold "PSR-E363 · регистрации" "   Piano: 001 Grand Piano · Synth / Solo: 102 Sawtooth Lead · Violas: 362 Viola" }
  \line { "SplitPnt (Fn 007) — последняя клавиша нижнего голоса. До4 в нотах = 060 (C3 на Yamaha)." }
  \line { \bold "A · т. 1" "   ≤ 074 (ре5): 001   /   выше: 102. Ответы Synth на ре5 и низкие струны звучат как Piano." }
  \line { \bold "B · т. 9, 58, 87" "   ≤ 065 (фа4): 362   /   выше: 102. Верхние струны в общей зоне играем лидом." }
  \line { \bold "C · т. 53" "   ≤ 074 (ре5): 102   /   выше: 362. Левая ведёт пульс, правая держит струны." }
  \line { \bold "D · т. 83" "   ≤ 062 (ре4): 102   /   выше: 362. Соло — левой; низкое си-бемоль струнных звучит лидом." }
  \line { "C можно вызвать в паузе до т. 47: тогда две длинные ноты в т. 51–52 тоже прозвучат лидом." }
  \line { \italic "Без транспозиции и Dual. Общие клавиши нажимать один раз. Слова — только в тактах с клавишными." }
}

\score {
  \compressMMRests <<
    \new Lyrics \with {
      \RemoveAllEmptyStaves
      \override VerticalAxisGroup.staff-affinity = #DOWN
      \override LyricText.font-size = #-1
      \override LyricText.self-alignment-X = #LEFT
    } \songWords ##f
    \parts
  >>
  \layout {
    indent = 17\mm
    short-indent = 14\mm
    \context {
      \Score
      barNumberVisibility = #all-bar-numbers-visible
      barNumberFormatter = #video-bar-number
      \override BarNumber.self-alignment-X = #LEFT
    }
    \context { \Staff \RemoveAllEmptyStaves }
    \context {
      \Voice
      fingeringOrientations = #'(up)
      \override Fingering.direction = #UP
    }
  }
}
\score { \removeWithTag #'print \parts \midi { } }
