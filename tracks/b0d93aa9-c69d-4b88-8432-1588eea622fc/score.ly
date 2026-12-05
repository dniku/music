\version "2.24.0"
\language "nederlands"

#(set-global-staff-size 16)
\paper {
  #(set-paper-size "a4")
  top-margin = 12\mm
  bottom-margin = 12\mm
  left-margin = 13\mm
  right-margin = 13\mm
  ragged-last-bottom = ##t
}
\header {
  title = "Lost in Space"
  composer = "Avantasia"
  subtitle = "Клавишные в группе · ручное снятие"
  subsubtitle = "R — правая, L — левая, skip — не играть. Номер такта и время ведут в клип."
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

% Each phrase carries its printed hand and its original MIDI track. Untagged
% skips keep all seven views on the same clock, including long rests.
pianoCell = \fixed c' { r8 e-4^\markup \small "Piano" d'-1 e-4 cis'-1 e-4 a-2 d-5 }
pulseR = \fixed c' { fis4-1-. d'-5-. cis'-4-. a-2-. }
pulseL = \fixed c' { fis4-5-. d'-1-. cis'-2-. a-3-. }
stack = \fixed c' { d'4-5~ <cis'-4~ d'~>4 <a-2 cis' d'>4 }
turnHigh = \fixed c' { e'4.-1 f'4.-2 c''4-5~ | c''8 f'4.-2 e'4-1 f'-2 }
turnLow = \fixed c' { e'4.-2 f'4.-3 c'4-1~ | c'8 f'4.-3 e'4-2 f'-3 }
voices = \fixed c' {
  << s1*2
     \tag #'(lh piano) { \pianoCell | g,8-5 d-3 d'-1 d-3 cis'-1 d-4 a-2 fis-3 }
     \tag #'(rh synth) { R1 | r4 d''4-5^\markup \small "Synth" cis''-4 a'8-2 r }
     \tag #'(extra violas) { R1 | r4 d4-1~ <cis-2~ d>4 <a,-4~ cis>8 a,8 }
  >>
  << s1*2
     \tag #'(rh synth) { r8 fis'8-2-. a'-4 fis'-2-. r fis'-2-. a'-4 fis'-2-. | R1 }
     \tag #'lh { << { b,4-1 r4 r2 | r8 b,2..-1 } \\ { fis,1-4~ | fis,1 } >> }
     \tag #'piano { b,4 r4 r2 }
     \tag #'violas { fis,1~ | fis,8~ <fis, b,>2.. }
  >>
  << s1
     \tag #'(rh piano) { r8 e-1^\markup \small "Piano" d'-5 e-1 cis'-4 e-1 a-3 d-1 }
     \tag #'(lh violas) { <e,-5 a,-2>1^\markup \small "Violas" }
  >>
  << s1
     \tag #'(rh synth) { r4 d''8-5^\markup \small "Synth" r cis''-4 r a'-3 d'-1 }
     \tag #'(lh piano) { g,8-5^\markup \small "Piano" d-3 d'-1 d-3 cis'-1 d-4 a-2 d-4 }
     \tag #'extra { <d,-5 g,-2>1 }
     \tag #'violas { <d,~ g,>1 }
  >>
  << s1*2
     \tag #'(rh synth) { d''8-5 r a'-3 d'-1 cis''-4 r r4 | R1 }
     \tag #'lh { \clef bass <d,-5 fis,-3>1^\markup \small "Violas + Piano" ~ | <d, fis,>4 r4 r2 }
     \tag #'piano { d,4 r4 r2 }
     \tag #'violas { <d,~ fis,~>1 | <d, fis,>4 r4 r2 }
  >>
  \barNumberCheck #9
  << s1*10
     \tag #'(lh violas) { R1*3 | r4 d4-1^\markup \small "Violas" ~ <cis-2~ d>8 cis8~ <a,-4~ cis>8 a,8 |
       e,1-4 | g,-2 | <d,-5 fis,-3>1~ | <d, fis,>1 | R1*2 }
  >>
  \barNumberCheck #19
  << s1*10
     \tag #'(rh synth) { \repeat unfold 5 { \pulseR } fis8-1 r \stack }
     \tag #'(lh synth) { s1*6 | \clef treble fis16-2 r8. r4 r2 }
     \tag #'(rh violas) { s1*6 | d''4.-5^\markup \small "Violas" r8 r2 | R1*3 }
  >>
  % The common E5/F5 attacks are played once by the right hand.
  \barNumberCheck #29
  << s1*8
     \tag #'(rh synth) { e'4.-1^\markup \small "Synth" f'4.-2 d''4-5~ | d''8 f'2.-2 r8 | R1*2 }
     \tag #'lh { r2. c''4-1~ | c''8 r8 r4 r2 }
     \tag #'violas { e'4. f'4. c''4~ | c''8 f'4. r2 | R1*2 | d''4. r8 r2 }
     \tag #'rh { s1*4 | d''4.-5^\markup \small "Violas" r8 r2 | R1*3 }
  >>
  \barNumberCheck #37
  << s1*10
     \tag #'(rh synth) { e'4.-1^\markup \small "Synth" f'4.-2 d''4-5~ | d''8 f'2-2~ f'8 r4 | R1*8 }
     \tag #'lh { r2. c''4-1~ | c''8 r4. e'2-1 | d'4.-2 r8 r2 | R1*7 }
     \tag #'violas { e'4. f'4. c''4~ | c''8 f'4. e'2 | d'4. r8 r2 }
  >>
  \barNumberCheck #47
  << s1*6
     \tag #'(rh synth) { r4 d'8-5 r cis'-4 r a8-2 r | \repeat unfold 5 { \pulseR } }
     \tag #'(lh violas) { R1*4 | cis1-2 | d1-1 }
  >>
  \barNumberCheck #53
  << s1*5
     \tag #'(lh synth) { \repeat unfold 3 { \pulseL }
       fis8-5 r d'4-1~ <cis'-2~ d'~>4 <a-3~ cis'~ d'~>4 |
       <fis-5 a cis' d'>8 r r4 r2 }
     \tag #'(rh violas) { <a'-1 cis''-4>1~ | <a' cis'' d''-5>1 | a'1-1 | R1 | d''4.-5 r8 r2 }
  >>
  << s1*15
     \tag #'(rh synth) { R1*3 | e'4.-1 f'4.-2 d''4-5 | f'2.-2~ f'8 r8 | R1*2 }
     \tag #'(rh violas) { s1*7 | d''4.-5^\markup \small "Violas" r8 r2 | R1*3 }
     \tag #'(rh synth) { s1*11 | e'4.-1^\markup \small "Synth" f'4.-2 d''4-5~ | d''8 f'2..-2 | d'8-1 r r4 r2 | R1 }
  >>
  \barNumberCheck #73
  << s1*10
     \tag #'(rh synth) { \turnHigh \turnLow \turnHigh \turnLow }
     \tag #'synth { s1*8 | e'4. f'4. c''4 | r8 f'4 r8 e'4 f' }
     \tag #'rh { s1*8 | e'4.-1 f'4-2~ f'16~ <f' c''-5~>16 c''4~ |
       c''8~ <f'-2~ c''>8 f'8 r8 e'4-1 f'4-2 }
     \tag #'violas { s1*5 | r8 f'4. e'4 c'4 |
       e4. <f~ g>8 f4 e4~ | e8 f4. e'8. c'16 c'4 |
       e'4. f'4~ f'16 c''16~ c''4~ | c''4 r4 r2 }
     \tag #'lh { R1*5 | r2. c'4-1 |
       e4.-4 <f-3~ g-2>8 f4 e4-4~ | e8 f4.-3 r8. c'16-1 c'4-1 }
  >>
  \barNumberCheck #83
  << s1*4
     \tag #'(rh violas) { r2 bes,2-1 | e2-2 f-3 }
     \tag #'rh { s1*2 | r2 c'2-3 }
     \tag #'violas { s1*2 | r2 <bes, c'>2 }
     \tag #'(rh violas) { s1*3 | e'2-2 f'4-3 r4 }
     \tag #'(lh solo) { \clef bass R1*2 | \tuplet 3/2 { d8-1^\markup \small "Solo" bes,-3 c-2 }
       \tuplet 3/2 { d8-1 bes,-2 f,-5 } }
     \tag #'lh { s1*2 | s2 bes,2-2^\markup \small "Violas" }
  >>
  \barNumberCheck #87
  << s1*16
     \tag #'(rh synth) { R1*6 | fis'4.-2 g'4.-3 d''4-5~ | d''8 g'4.-3 r2 | R1*6 |
       fis'4.-2 g'4.-3 d''4-5~ | d''8 g'2-3 r8 r4 }
  >>
  \barNumberCheck #103
}

% List the sources in playing order if a hand changes parts within the system.
row = #(define-music-function (bars right left) (integer? list? list?)
  (define (label names hand)
    (make-right-column-markup
     (map (lambda (name) (format #f "~a (~a)" name hand)) names)))
  (let ((r (label right "R")) (l (label left "L")))
    #{
      <<
        \tag #'upper { \set Staff.instrumentName = #r \set Staff.shortInstrumentName = #r }
        \tag #'lower { \set Staff.instrumentName = #l \set Staff.shortInstrumentName = #l }
      >>
      s1*#bars
    #}))

lineBreaks = {
  \autoLineBreaksOff
  \row 4 #'(Synth) #'(Piano Violas) \break
  \row 4 #'(Piano Synth) #'(Violas Piano) \break
  \row 10 #'() #'(Violas) \break
  \row 6 #'(Synth) #'() \break
  \row 8 #'(Violas Synth) #'(Synth Violas) \break
  \row 8 #'(Violas Synth) #'(Violas) \break
  \row 9 #'(Synth) #'() \pageBreak
  \row 3 #'(Synth) #'(Violas) \break
  \row 5 #'(Violas) #'(Synth) \break
  \row 7 #'(Synth) #'() \break
  \row 8 #'(Violas Synth) #'() \break
  \row 5 #'(Synth) #'() \break
  \row 5 #'(Synth) #'(Violas) \break
  \row 4 #'(Violas) #'("Synth solo" Violas) \break
  \row 16 #'(Synth) #'() \bar "|."
}

registrations = {
  \mark \markup \box "A"
  s1*8 \mark \markup \box "B"
  s1*44 \mark \markup \box "C"
  s1*5 \mark \markup \box "B"
  s1*25 \mark \markup \box "D"
  s1*4 \mark \markup \box "B"
}

keyboard = \new StaffGroup <<
  \new Staff { \global \tempo 4 = #tempoBpm
    << \keepWithTag #'rh \voices \keepWithTag #'upper \lineBreaks \registrations >> }
  \new Staff { \global << \keepWithTag #'lh \voices \keepWithTag #'lower \lineBreaks >> }
  \new Staff \with { instrumentName = "Violas (skip)" shortInstrumentName = "Violas (skip)"
    \magnifyStaff #4/5 }
    { \global \clef bass \keepWithTag #'extra \voices }
>>

midiPart =
#(define-music-function (part sound) (symbol? string?)
   #{ \new Staff = #(symbol->string part) \with { midiInstrument = #sound }
      { \global \keepWithTag #part \voices } #})

\markup \small \column {
  \line { \bold "PSR-E363 · регистрации" "   Piano: 001 Grand Piano · Synth / Solo: 102 Sawtooth Lead · Violas: 362 Viola" }
  \line { "SplitPnt (Fn 007) — последняя клавиша нижнего голоса. До4 в нотах = 060 (C3 на Yamaha)." }
  \line { \bold "A · т. 1" "   ≤ 074 (ре5): 001   /   выше: 102. Ответы Synth на ре5 и низкие струны звучат как Piano." }
  \line { \bold "B · т. 9, 58, 87" "   ≤ 065 (фа4): 362   /   выше: 102. Верхние струны в общей зоне играем лидом." }
  \line { \bold "C · т. 53" "   ≤ 074 (ре5): 102   /   выше: 362. Левая ведёт пульс, правая держит струны." }
  \line { \bold "D · т. 83" "   ≤ 062 (ре4): 102   /   выше: 362. Соло — левой; низкое си-бемоль струнных звучит лидом." }
  \line { "C можно вызвать в паузе до т. 47: тогда две длинные ноты в т. 51–52 тоже прозвучат лидом." }
  \line { \italic "Без транспозиции и Dual. Общие клавиши нажимать один раз." }
}

\score {
  \compressMMRests \keyboard
  \layout {
    indent = 25\mm
    short-indent = 25\mm
    \context {
      \Score
      \override Fingering.color = #red
      barNumberVisibility = #all-bar-numbers-visible
      barNumberFormatter = #video-bar-number
      \override BarNumber.self-alignment-X = #LEFT
    }
    \context { \Staff \RemoveAllEmptyStaves }
  }
}
\score {
  \new StaffGroup <<
    \midiPart #'synth "lead 2 (sawtooth)"
    \midiPart #'solo "lead 2 (sawtooth)"
    \midiPart #'violas "viola"
    \midiPart #'piano "acoustic grand"
  >>
  \midi { \tempo 4 = #tempoBpm }
}
