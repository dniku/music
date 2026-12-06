\version "2.24.0"

% Wording: corrected lyrics supplied by the user on 2026-10-10; the copied
% site's recommendation block is omitted. Phrase breaks are informed by
% reference/lyrics/Avantasia-Lost_In_Space.pdf, not its erroneous wording.
% These are editorial phrase anchors, NOT a syllable-by-syllable vocal part:
% the piano arrangement differs from the sung melody. No MIDI lyrics/notes.

% In the live score replace phrases over tacet bars with a single equal-length skip.
withWords = #(define-music-function (show? phrase) (boolean? ly:music?)
  (if show? phrase (skip-of-length phrase)))

% Pass the Unicode titles into embedded LilyPond rather than reparsing literals there.
verseOneTitle = "Куплет 1"
verseTwoTitle = "Куплет 2"
chorusTitle = "Припев"
bridgeTitle = "Бридж"

#(define (section-words full? title words)
   (if full?
       (markup #:general-align Y DOWN #:column (#:small #:bold title words))
       words))

chorusWords = #(define-music-function (full? opening?) (boolean? boolean?)
  #{ \lyricmode {
  % Fourteen-bar core; the interlude after it differs between occurrences.
  \withWords #full? { \break }
  \withWords #opening? { \skip 4 \markup #(section-words full? chorusTitle "How could I know,")2. | }
  \withWords #full? {
    \skip 4 "how could I know?"2. |
    \skip 8 "That I'll get"8*7 |
    \skip 4 "lost in space"2. |
  }
  \skip 4. "to roam"8*5 |
  \skip 4 "forever"2. |
  \skip 1*2 |
  \withWords #opening? { \skip 4 "How could I know,"2. | }
  \withWords #full? {
    \skip 4 "how could I see?"2. |
    \skip 8 "Feeling like"8*7 |
    \skip 4 "lost in space"2. |
  }
  \skip 4. "to roam"8*5 |
  \skip 4 "forever"2. |
  } #})

songWords = #(define-music-function (full?) (boolean?)
  #{ \lyricmode {
  \skip 1*7 |
  \withWords #full? { \break }
  % Verse 1, bars 8–24. The first phrase is a pickup, before timestamp 0:21.70.
  \skip 4. \markup #(section-words full? verseOneTitle "Another star")8*5 |
  \withWords #full? {
    \skip 2. "has fallen"4 |
    \skip 2. "without sound"4 |
    \skip 1 |
  }
  \skip 4. "Another spark"8*5 |
  \skip 2. "has burned out"4 |
  \skip 4 "in the cold"2. |
  \skip 1 |
  \skip 4. "Another door"8*5 |
  \withWords #full? {
    \skip 2. "to barrens"4 |
    \skip 8 "standing open"8*7 |
  }
  \skip 1 |
  \skip 2 "And who is there"2 |
  \skip 2. "to tell me"4 |
  \skip 4 "not to give in,"2. |
  \skip 4 "not to go?"2. |
  \skip 1 |
  \barNumberCheck #25

  \chorusWords #full? ##t
  \skip 1 |
  \barNumberCheck #40
  \withWords #full? { \pageBreak }

  % Verse 2, bars 40–56.
  \withWords #full? {
    \skip 4. \markup #(section-words full? verseTwoTitle "I'm crawling down,")8*5 |
    \skip 2. "the doorway"4 |
    \skip 4 "to the badlands"2. |
    \skip 1 |
    \skip 4. "Been kicking down"8*5 |
    \skip 8*5 "all your hurdles"4. |
    \skip 4 "to the black"2. |
  }
  \skip 1 |
  \skip 4. "And all the damage"8*5 |
  \skip 8*5 "fading in the"4. |
  \skip 4 "rear view mirror"2. |
  \skip 1 |
  \skip 2 "And the demons"2 |
  \skip 2. "are calling me,"4 |
  \skip 4 "they're dragging"2. |
  \skip 4 "me away"2. |
  \skip 1 |
  \barNumberCheck #57

  \chorusWords #full? ##t
  \skip 1*2 |
  \barNumberCheck #73
  \withWords #full? { \pageBreak }

  \markup #(section-words full? bridgeTitle "Lost in space,")1*2 |
  "lost in time"1*2 |
  "Lost in space,"1*2 |
  "lost in time"1*2 |
  "Lost in space"1*2 |
  \barNumberCheck #83
  \withWords #full? { \break }
  \skip 1*4 |
  \withWords #full? {
    \skip 4 "How could I know,"2. |
    \skip 4 "how could I"2. |
  }
  \barNumberCheck #89

  % In the final chorus the live keyboard parts only play the two answers.
  \chorusWords #full? #full?
  \barNumberCheck #103
  } #})
