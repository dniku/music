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
  subtitle = "Клавишные партии · ручное снятие"
  subsubtitle = "В начале строки — номер такта и время в клипе на YouTube."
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

% All parts use scientific pitch: in \fixed c' an unmarked c is C4.
piano = \fixed c' {
  r8 e d' e cis' e a d | g, d d' d cis' d a fis | b,4 r4 r2 | R1 |
  r8 e d' e cis' e a d | g, d d' d cis' d a d | d,4 r4 r2 |
  R1*95 \barNumberCheck #103
}

pulse = \fixed c' { fis4-. d'-. cis'-. a-. | }
stack = \fixed c' { d'4~ <cis'~ d'~>4 <a cis' d'>4 }
turnHigh = \fixed c' { e'4. f'4. c''4~ | c''8 f'4. e'4 f' | }
turnLow  = \fixed c' { e'4. f'4. c'4~  | c'8  f'4. e'4 f' | }

synth = \fixed c' {
  R1 | r4 d''4 cis''4 a'8 r | r8 fis'-. a' fis'-. r fis'-. a' fis'-. |
  R1*2 | r4 d''8 r cis'' r a' d' | d''8 r a' d' cis'' r r4 |
  R1*11 \barNumberCheck #19
  \repeat unfold 5 { \pulse }
  fis8 r \stack | fis16 r8. r4 r2 | R1*3 |
  \barNumberCheck #29
  e'4. f'4. d''4~ | d''8 f'2. r8 | R1*6 |
  e'4. f'4. d''4~ | d''8 f'2~ f'8 r4 | R1*8 |
  \barNumberCheck #47
  r4 d'8 r cis' r a r | \repeat unfold 8 { \pulse }
  fis8 r d'4~ <cis'~ d'~>4 <a~ cis'~ d'~>4 |
  <fis a cis' d'>8 r r4 r2 | R1*3 |
  \barNumberCheck #61
  e'4. f'4. d''4 | f'2.~ f'8 r8 | R1*6 |
  e'4. f'4. d''4~ | d''8 f'2.. | d'8 r r4 r2 | R1 |
  \barNumberCheck #73
  \turnHigh \turnLow \turnHigh \turnLow
  e'4. f'4. c''4 | r8 f'4 r8 e'4 f' |
  R1*10 \barNumberCheck #93
  fis'4. g'4. d''4~ | d''8 g'4. r2 | R1*6 |
  fis'4. g'4. d''4~ | d''8 g'2 r8 r4 | \barNumberCheck #103
}

violas = \fixed c' {
  \clef bass
  R1 | r4 d4~ <cis~ d>4 <a,~ cis>8 a,8 |
  fis,1~ | fis,8~ <fis, b,>2.. | <e, a,>1 |
  <d,~ g,>1 | <d,~ fis,~>1 | <d, fis,>4 r4 r2 |
  R1*3 \barNumberCheck #12
  r4 d4~ <cis~ d>8 cis8~ <a,~ cis>8 a,8 |
  e,1 | g,1 | <d, fis,>1~ | <d, fis,>1 | R1*8 |
  \barNumberCheck #25
  \clef treble d''4. r8 r2 | R1*3 |
  e'4. f'4. c''4~ | c''8 f'4. r2 | R1*2 |
  d''4. r8 r2 | R1*3 |
  e'4. f'4. c''4~ | c''8 f'4. e'2 | d'4. r8 r2 | R1*11 |
  \barNumberCheck #51
  cis1 | d1 | <a' cis''>1~ | <a' cis'' d''>1 | a'1 | R1 |
  d''4. r8 r2 | R1*7 | d''4. r8 r2 | R1*12 |
  \barNumberCheck #78
  r8 f'4. e'4 c'4 |
  e4. <f~ g>8 f4 e4~ |
  e8 f4. e'8. c'16 c'4 |
  e'4. f'4~ f'16 c''16~ c''4~ | c''4 r4 r2 |
  r2 bes,2 | e2 f2 | r2 <bes, c'>2 | e'2 f'4 r4 |
  R1*16 \barNumberCheck #103
}

solo = \fixed c' {
  R1*84 | \tuplet 3/2 { d8 bes, c } \tuplet 3/2 { d8 bes, f, } r2 |
  R1*17 \barNumberCheck #103
}

% Breaks are shared so that layers at the same instant remain vertically aligned.
lineBreaks = {
  \autoLineBreaksOff
  s1*4 \break s1*4 \break s1*10 \break s1*7 \break
  s1*7 \break s1*8 \break s1*9 \pageBreak s1*7 \break
  s1*8 \break s1*8 \break s1*4 \break s1*4 \break
  s1*6 \break s1*8 \break s1*8 \bar "|."
}

parts = \new StaffGroup <<
  \new Staff = "synth" \with {
    instrumentName = "Synth" shortInstrumentName = "Synth" midiInstrument = "lead 2 (sawtooth)"
  } { \global \tempo 4 = #tempoBpm << \synth \tag #'print \lineBreaks >> }
  \new Staff = "solo" \with {
    instrumentName = "Synth solo" shortInstrumentName = "Solo" midiInstrument = "lead 2 (sawtooth)"
  } { \global \solo }
  \new Staff = "violas" \with {
    instrumentName = "Violas" shortInstrumentName = "Violas" midiInstrument = "viola"
  } { \global \violas }
  \new Staff = "piano" \with {
    instrumentName = "Piano" shortInstrumentName = "Piano" midiInstrument = "acoustic grand"
  } { \global \piano }
>>

\score {
  \compressMMRests \parts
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
  }
}
\score { \removeWithTag #'print \parts \midi { } }
