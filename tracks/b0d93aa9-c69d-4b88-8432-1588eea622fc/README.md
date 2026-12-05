# Avantasia — «Lost in Space»

[score.ly](score.ly) — основная версия со вступлением, публикуемая на Pages и собираемая командой `render-avantasia--lost-in-space`. Ритм и синхронизация рук ещё черновые.

[piano-roll.ly](piano-roll.ly) — отдельная черновая фортепианная аранжировка, восстановленная из видео. Она сохранена в репозитории и собирается командой `render-lost-in-space-piano-roll`, но не публикуется в карточке песни. Метод и ограничения — [piano-roll/README.md](piano-roll/README.md).

## Источники

[Черновик по MIDI коллеги](drafts/colleague.ly) — четыре клавишные партии из предоставленного `lost-in-space-human.midi` (исходник в DVC: `reference/lost-in-space-human.midi`). В нотации первый пустой такт файла опущен, исполнительские отклонения округлены; точные длительности остаются в исходном MIDI. Сборка PDF и нотного MIDI: `nix run .#dvc -- repro --single-item tracks/b0d93aa9-c69d-4b88-8432-1588eea622fc/dvc.yaml:render-colleague`. На сайте этот вариант не публикуется.

Выбранная студийная запись, релизный контекст и внешние источники описаны
в [recordings.json](reference/recordings.json). MusicBrainz различает студийную,
radio edit, alternate, extended, video и концертные версии. Тождество
YouTube-референса конкретной Recording не подтверждено.

### Текст фортепианной аранжировки

`reference/lyrics/Avantasia-Lost_In_Space.pdf` предоставлен пользователем 10 октября
2026 года и сохранён без изменений через DVC. В документе указан сайт
pisnicky-akordy.cz, но точный URL неизвестен.

В PDF есть ошибки в словах, поэтому он использован только для деления
на фразы. Текст в [piano-roll-lyrics.ily](piano-roll-lyrics.ily) взят
из исправленного варианта, присланного пользователем в тот же день;
посторонний блок рекомендаций сайта исключён.
