{
  description = "LilyPond workspace for multiple music tracks";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = lib.genAttrs systems;
      pkgsFor = system: import nixpkgs { inherit system; };

      tracksDirectory = ./tracks;
      trackIds = builtins.attrNames (
        lib.filterAttrs (_: kind: kind == "directory") (builtins.readDir tracksDirectory)
      );
      aliasCatalog = builtins.fromJSON (builtins.readFile ./aliases.json);
      aliasTrackIds = builtins.attrNames aliasCatalog.tracks;
      tracks = lib.genAttrs trackIds (
        trackId:
        let
          directory = tracksDirectory + "/${trackId}";
          metadataPath = directory + "/reference/recordings.json";
          scoreDirectory = builtins.path {
            path = directory;
            name = "${trackId}-score-source";
            filter =
              path: type:
              path == toString directory
              || (
                type == "regular"
                && builtins.dirOf path == toString directory
                && (lib.hasSuffix ".ly" path || lib.hasSuffix ".ily" path)
              );
          };
        in
        {
          inherit directory metadataPath scoreDirectory;
          publication = {
            name = "${trackId}-score";
            source = "score.ly";
          };
        }
      );
      trackAliases =
        let
          aliasPairs = lib.concatMap (
            trackId:
            let
              trackAliasConfig = aliasCatalog.tracks.${trackId};
            in
            map (alias: {
              name = alias;
              value = trackId;
            }) ([ trackAliasConfig.primaryAlias ] ++ trackAliasConfig.aliases)
          ) trackIds;
          aliases = map (aliasPair: aliasPair.name) aliasPairs;
          reservedAliases = [
            "artifacts"
            "default"
            "pdfs"
            "site"
          ];
        in
        assert aliasCatalog.schemaVersion == 3;
        assert lib.all (trackId: builtins.hasAttr trackId aliasCatalog.tracks) trackIds;
        assert lib.all (trackId: builtins.elem trackId trackIds) aliasTrackIds;
        assert builtins.length aliases == builtins.length (lib.unique aliases);
        assert lib.all (
          alias: !(builtins.elem alias reservedAliases) && !(builtins.elem alias trackIds)
        ) aliases;
        assert lib.all (alias: builtins.match "^[a-z0-9]+(-+[a-z0-9]+)*$" alias != null) aliases;
        lib.listToAttrs aliasPairs;

      primaryAliasesByTrackId = lib.genAttrs trackIds (
        trackId: aliasCatalog.tracks.${trackId}.primaryAlias
      );

      siteConfig = {
        title = "Музыкальные транскрипции";
        description = "Рабочие партитуры, партии и нотные разборы в PDF, MIDI и MP3.";
        repositoryUrl = "https://github.com/dniku/music";
      };

      practice = [
        {
          id = "blown-away-drums-practice";
          trackId = "e889154d-ae2d-43f0-bd2d-df87d068c0f3";
          title = "Барабаны · 45 → 85 BPM";
          source = "drums.csv";
          loop = false;
          description = "Практика: +1 BPM каждые 4 такта. Заданный рисунок, не транскрипция записи.";
          duration = null;
          pdfFor = null;
        }
        {
          id = "blown-away-drums-loop";
          trackId = "e889154d-ae2d-43f0-bd2d-df87d068c0f3";
          title = "Барабаны · 85 BPM · 4 такта";
          description = "Тот же рисунок без ускорения и отсчёта. Четыре такта 4/4; плеер повторяет цикл автоматически.";
          source = "drums-85-bpm-4-bars.csv";
          loop = true;
          duration = "11.294112";
          pdfFor = null;
        }
        {
          id = "mother-earth-drums-draft";
          source = "drums.csv";
          loop = false;
          trackId = "9077f130-512d-4b88-afe4-8ad8e13ce39e";
          title = "Барабаны · черновик";
          description = "Приблизительное распознавание атак: бочка, малый, условный хай-хэт. Вступление с 0:28; возможны пропуски и лишние удары.";
          duration = "331.301";
          pdfFor = motherEarthDrumScoreFor;
        }
      ];

      motherEarthDrumScoreFor =
        system:
        let
          pkgs = pkgsFor system;
          source = pkgs.stdenvNoCC.mkDerivation {
            name = "mother-earth-drum-notation";
            src = ./scripts/drum-score;
            nativeBuildInputs = [
              pkgs.python3
              pkgs.ruff
              pkgs.pyrefly
            ];
            doCheck = true;
            checkPhase = ''
              ruff format --check .
              ruff check .
              pyrefly check convert.py test_convert.py
              python3 -m unittest discover
            '';
            installPhase = ''
              mkdir -p "$out"
              python3 convert.py ${./tracks/9077f130-512d-4b88-afe4-8ad8e13ce39e/practice/drums.csv} > "$out/drums-generated.ily"
              cp ${./tracks/9077f130-512d-4b88-afe4-8ad8e13ce39e/practice/drums.ly} "$out/score.ly"
            '';
          };
        in
        scoreSourceFor system "mother-earth-drums-score" source "score.ly";

      practiceFor =
        system: item:
        let
          pkgs = pkgsFor system;
          source = builtins.path {
            path = tracks.${item.trackId}.directory + "/practice/${item.source}";
            name = "${item.id}.csv";
          };
        in
        pkgs.runCommand item.id
          {
            nativeBuildInputs = [
              pkgs.midicsv
              (midiAuditionRendererFor system)
            ];
          }
          ''
            mkdir -p "$out"
            csvmidi ${source} "$out/drums.midi"
            midicsv "$out/drums.midi" roundtrip.csv
            cmp ${source} roundtrip.csv
            render-midi-audition "$out/drums.midi" "$out/drums.mp3" ${
              lib.optionalString (item.duration != null) item.duration
            }
          '';

      siteTracks = lib.sort (left: right: builtins.lessThan left.sortKey right.sortKey) (
        map (
          trackId:
          let
            metadata = builtins.fromJSON (builtins.readFile tracks.${trackId}.metadataPath);
            identity =
              if metadata.schemaVersion == 2 then
                {
                  inherit (metadata.canonicalRecording) artist title;
                  entityType = "recording";
                  releaseYear = metadata.canonicalRecording.musicbrainz.releaseYear or null;
                }
              else if metadata.schemaVersion == 3 then
                {
                  inherit (metadata.canonicalWork) title;
                  artist = metadata.canonicalWork.composer;
                  entityType = "work";
                  releaseYear = null;
                }
              else
                throw "Unsupported metadata schema for ${trackId}";
          in
          {
            inherit trackId;
            alias = primaryAliasesByTrackId.${trackId};
            inherit (identity)
              artist
              title
              entityType
              releaseYear
              ;
            inherit (tracks.${trackId}.publication) source;
            sortKey = "${identity.artist} — ${identity.title}";
          }
        ) trackIds
      );

      scoreSourceFor =
        system: name: directory: source:
        let
          pkgs = pkgsFor system;
        in
        pkgs.runCommand name
          {
            FONTCONFIG_FILE = pkgs.makeFontsConf { fontDirectories = [ pkgs.dejavu_fonts ]; };
            nativeBuildInputs = [
              pkgs.lilypond
              pkgs.qpdf
            ];
          }
          ''
            mkdir -p "$out"
            export XDG_CACHE_HOME="$TMPDIR/xdg-cache"
            mkdir -p "$XDG_CACHE_HOME/fontconfig"
            export SOURCE_DATE_EPOCH=946684800
            lilypond \
              --include=${directory} \
              --output="$out/score" \
              ${directory}/${source}
            qpdf \
              --empty \
              --pages "$out/score.pdf" 1-z \
              -- \
              --remove-info \
              --remove-metadata \
              --static-id \
              "$out/score.normalized.pdf"
            mv -- "$out/score.normalized.pdf" "$out/score.pdf"
            test -s "$out/score.pdf"
            test -s "$out/score.midi"
          '';

      scoreFor =
        system: trackId:
        scoreSourceFor system "${trackId}-score" tracks.${trackId}.scoreDirectory "score.ly";

      publishedScoreFor =
        system: trackId:
        let
          track = tracks.${trackId};
        in
        scoreSourceFor system track.publication.name track.scoreDirectory track.publication.source;

      pianoRoll = {
        trackId = "b0d93aa9-c69d-4b88-8432-1588eea622fc";
        name = "lost-in-space-piano-roll";
        source = "piano-roll.ly";
      };
      pianoRollScoreFor =
        system:
        scoreSourceFor system pianoRoll.name tracks.${pianoRoll.trackId}.scoreDirectory pianoRoll.source;
      pianoRollRecoveryFor =
        system:
        let
          pkgs = pkgsFor system;
        in
        pkgs.stdenvNoCC.mkDerivation {
          pname = "recover-${pianoRoll.name}";
          version = "1";
          src = tracks.${pianoRoll.trackId}.directory + "/piano-roll";
          nativeBuildInputs = [
            pkgs.python3
            pkgs.ruff
            pkgs.pyrefly
            pkgs.makeWrapper
          ];
          doCheck = true;
          checkPhase = ''
            ruff format --check .
            ruff check .
            pyrefly check recover.py test_recover.py
            python3 -m unittest discover --pattern 'test_*.py'
          '';
          installPhase = ''
            install -Dm644 recover.py "$out/lib/recover.py"
            makeWrapper ${pkgs.python3}/bin/python3 "$out/bin/recover-${pianoRoll.name}" \
              --add-flags "$out/lib/recover.py" \
              --prefix PATH : ${lib.makeBinPath [ pkgs.ffmpeg ]}
          '';
        };

      midiAlignmentFor =
        system:
        let
          pkgs = pkgsFor system;
          python = pkgs.python3.withPackages (ps: [ ps.mido ]);
        in
        pkgs.stdenvNoCC.mkDerivation {
          pname = "align-midi";
          version = "1";
          src = ./scripts/midi-alignment;
          nativeBuildInputs = [
            python
            (midiAuditionRendererFor system)
            pkgs.ffmpeg
            pkgs.ruff
            pkgs.pyrefly
            pkgs.makeWrapper
          ];
          doCheck = true;
          checkPhase = ''
            ruff format --check .
            ruff check .
            pyrefly check align.py test_align.py
            python3 -m unittest discover
          '';
          installPhase = ''
            install -Dm644 align.py "$out/lib/align.py"
            makeWrapper ${python}/bin/python3 "$out/bin/align-midi" \
              --add-flags "$out/lib/align.py"
          '';
        };

      midiAuditionRendererFor =
        system:
        let
          pkgs = pkgsFor system;
        in
        pkgs.writeShellApplication {
          name = "render-midi-audition";
          runtimeInputs = [
            pkgs.coreutils
            pkgs.ffmpeg
            pkgs.timidity
          ];
          text = builtins.readFile ./scripts/render-midi-audition;
        };

      publishedScoreMp3For =
        system: trackId:
        let
          pkgs = pkgsFor system;
          score = publishedScoreFor system trackId;
          renderer = midiAuditionRendererFor system;
        in
        pkgs.runCommand "${trackId}-score-mp3"
          {
            nativeBuildInputs = [ renderer ];
          }
          ''
            mkdir -p "$out"
            render-midi-audition \
              ${score}/score.midi \
              "$out/score.mp3"
            test -s "$out/score.mp3"
          '';

      metadataFor =
        system: trackId:
        let
          pkgs = pkgsFor system;
          track = tracks.${trackId};
        in
        pkgs.runCommand "${trackId}-metadata-check"
          {
            nativeBuildInputs = [ pkgs.jq ];
          }
          ''
            jq --exit-status \
              --arg track_id "${trackId}" '
              (if .schemaVersion == 2 then
                .canonicalRecording.musicbrainz.recordingMbid == $track_id
                and (.canonicalRecording.title | strings | length > 0)
                and (.canonicalRecording.artist | strings | length > 0)
              elif .schemaVersion == 3 then
                .canonicalWork.musicbrainz.workMbid == $track_id
                and (.canonicalWork.title | strings | length > 0)
                and (.canonicalWork.composer | strings | length > 0)
              else false end)
              and ($track_id
                | test("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"))
              and (.assets | arrays)
              and ([.assets[] |
                (.path | strings | length > 0)
                and (.role | strings | length > 0)
                and (.durationSeconds | numbers | . > 0)
                and (.sha256 | strings | test("^[0-9a-f]{64}$"))
                and (.identity.status | strings | length > 0)
              ] | all)
            ' ${track.metadataPath} >/dev/null
            touch "$out"
          '';

      scoresFor = system: lib.genAttrs trackIds (scoreFor system);
      publishedScoreMp3sFor = system: lib.genAttrs trackIds (publishedScoreMp3For system);

      allScoresFor =
        system:
        let
          pkgs = pkgsFor system;
          scores = scoresFor system;
        in
        pkgs.linkFarm "music-scores" (lib.mapAttrsToList (name: path: { inherit name path; }) scores);

      scoreBundleFor =
        system: name: extensions:
        let
          pkgs = pkgsFor system;
          scores = lib.genAttrs trackIds (publishedScoreFor system);
        in
        pkgs.runCommand name { } (
          ''
            mkdir -p "$out"
          ''
          + lib.concatMapStrings (
            trackId:
            let
              alias = primaryAliasesByTrackId.${trackId};
            in
            lib.concatMapStrings (extension: ''
              cp -- ${scores.${trackId}}/score.${extension} "$out/${alias}.${extension}"
            '') extensions
          ) trackIds
        );

      pdfBundleFor = system: scoreBundleFor system "music-score-pdfs" [ "pdf" ];

      artifactBundleFor =
        system:
        scoreBundleFor system "music-score-artifacts" [
          "midi"
          "pdf"
        ];

      siteTrackCardFor =
        track:
        let
          alias = lib.escapeXML track.alias;
          artist = lib.escapeXML track.artist;
          title = lib.escapeXML track.title;
          releaseDetails =
            (lib.optionalString (track.releaseYear != null) "${toString track.releaseYear} · ")
            + "PDF + MIDI + MP3";
          identityUrl = "https://musicbrainz.org/${track.entityType}/${track.trackId}";
          scoreUrl = "${siteConfig.repositoryUrl}/blob/main/tracks/${track.trackId}/${track.source}";
        in
        ''
          <article class="score-card">
            <p class="score-card__artist">${artist}</p>
            <h3>${title}</h3>
            <p class="score-card__meta">${releaseDetails}</p>
            <div class="score-card__actions">
              <a class="button button--primary" href="scores/${alias}.pdf">Открыть PDF</a>
              <a class="button" href="scores/${alias}.midi" download>Скачать MIDI</a>
            </div>
            <div class="score-card__audio">
              <div class="score-card__audio-heading">
                <span>Синтез партитуры</span>
                <a href="scores/${alias}.mp3" download>Скачать MP3</a>
              </div>
              <audio controls preload="none">
                <source src="scores/${alias}.mp3" type="audio/mpeg">
                <a href="scores/${alias}.mp3" download>Скачать MP3</a>
              </audio>
            </div>
            ${lib.optionalString (lib.any (item: item.trackId == track.trackId) practice) ''
              <details class="score-card__practice">
                <summary>Практика и черновики</summary>
                ${lib.concatMapStrings (item: ''
                  <div class="score-card__audio">
                    <h4>${lib.escapeXML item.title}</h4>
                    <p class="score-card__meta">${lib.escapeXML item.description}</p>
                    <div class="score-card__audio-heading">
                      ${lib.optionalString (
                        item.pdfFor != null
                      ) ''<a href="practice/${item.id}.pdf">Открыть PDF</a>''}
                      <a href="practice/${item.id}.midi" download>Скачать MIDI</a>
                      <a href="practice/${item.id}.mp3" download>Скачать MP3</a>
                    </div>
                    <audio controls ${lib.optionalString item.loop "loop"} preload="none" aria-label="${lib.escapeXML item.title}">
                      <source src="practice/${item.id}.mp3" type="audio/mpeg">
                      <a href="practice/${item.id}.mp3" download>Скачать MP3</a>
                    </audio>
                  </div>
                '') (builtins.filter (item: item.trackId == track.trackId) practice)}
              </details>
            ''}
            <p class="score-card__links">
              <a href="${identityUrl}">MusicBrainz</a>
              <a href="${scoreUrl}">Исходник LilyPond</a>
            </p>
          </article>
        '';

      siteFor =
        system:
        let
          pkgs = pkgsFor system;
          artifacts = artifactBundleFor system;
          scoreMp3s = publishedScoreMp3sFor system;
          trackCount = builtins.length siteTracks;
          practiceFileCount = 2 * builtins.length practice + lib.count (item: item.pdfFor != null) practice;
          trackCards = lib.concatMapStringsSep "\n" siteTrackCardFor siteTracks;
          index = pkgs.writeText "index.html" (
            builtins.replaceStrings
              [
                "@@SITE_TITLE@@"
                "@@SITE_DESCRIPTION@@"
                "@@TRACK_COUNT@@"
                "@@TRACK_CARDS@@"
                "@@REPOSITORY_URL@@"
              ]
              [
                (lib.escapeXML siteConfig.title)
                (lib.escapeXML siteConfig.description)
                (toString trackCount)
                trackCards
                siteConfig.repositoryUrl
              ]
              (builtins.readFile ./site/index.html.in)
          );
        in
        pkgs.runCommand "music-pages"
          {
            nativeBuildInputs = [ pkgs.findutils ];
          }
          (
            ''
              mkdir -p "$out/scores" "$out/practice"
              install --mode=0644 -- ${index} "$out/index.html"
              install --mode=0644 -- ${./site/styles.css} "$out/styles.css"
            ''
            + lib.concatMapStrings (track: ''
              install --mode=0644 -- \
                ${artifacts}/${track.alias}.pdf \
                "$out/scores/${track.alias}.pdf"
              install --mode=0644 -- \
                ${artifacts}/${track.alias}.midi \
                "$out/scores/${track.alias}.midi"
              install --mode=0644 -- \
                ${scoreMp3s.${track.trackId}}/score.mp3 \
                "$out/scores/${track.alias}.mp3"
            '') siteTracks
            + lib.concatMapStrings (item: ''
              install --mode=0644 -- ${practiceFor system item}/drums.midi "$out/practice/${item.id}.midi"
              install --mode=0644 -- ${practiceFor system item}/drums.mp3 "$out/practice/${item.id}.mp3"
              ${lib.optionalString (item.pdfFor != null) ''
                install --mode=0644 -- ${item.pdfFor system}/score.pdf "$out/practice/${item.id}.pdf"
              ''}
            '') practice
            + ''
              # Hash the built files, not their sources or the Git revision.
              # Keep stable filenames for CI and existing direct download links.
              for artifact in "$out"/scores/* "$out"/practice/*; do
                artifact_hash="$(sha256sum -- "$artifact" | cut --delimiter=' ' --fields=1)"
                artifact_url="''${artifact#"$out/"}"
                substituteInPlace "$out/index.html" \
                  --replace-fail "\"$artifact_url\"" "\"$artifact_url?sha256=$artifact_hash\""
              done

              # Check every download and audio-player URL against the final bytes.
              while IFS= read -r artifact_url; do
                artifact_path="''${artifact_url%%\?*}"
                artifact_hash="$(sha256sum -- "$out/$artifact_path" | cut --delimiter=' ' --fields=1)"
                test "$artifact_url" = "$artifact_path?sha256=$artifact_hash"
              done < <(
                grep --only-matching --extended-regexp '(href|src)="(scores|practice)/[^"]+"' "$out/index.html" \
                  | cut --delimiter='"' --fields=2
              )

              test "$(grep --count 'class="score-card"' "$out/index.html")" -eq ${toString trackCount}
              test "$(find "$out/scores" -type f -name '*.pdf' | wc --lines)" -eq ${toString trackCount}
              test "$(find "$out/scores" -type f -name '*.midi' | wc --lines)" -eq ${toString trackCount}
              test "$(find "$out/scores" -type f -name '*.mp3' | wc --lines)" -eq ${toString trackCount}
              test "$(find "$out/scores" -type f | wc --lines)" -eq ${toString (3 * trackCount)}
              test "$(find "$out/practice" -type f | wc --lines)" -eq ${toString practiceFileCount}
              test "$(find "$out" -type f | wc --lines)" -eq ${toString (2 + 3 * trackCount + practiceFileCount)}

              if find "$out" -type l -print -quit | grep --quiet .; then
                echo "Site output contains a symbolic link" >&2
                exit 1
              fi
              if find "$out" -type f -links +1 -print -quit | grep --quiet .; then
                echo "Site output contains a hard link" >&2
                exit 1
              fi
              if find "$out/scores" -type f \
                ! \( -name '*.pdf' -o -name '*.midi' -o -name '*.mp3' \) \
                -print -quit | grep --quiet .; then
                echo "Site output contains an unexpected score artifact" >&2
                exit 1
              fi
            ''
          );

      renderCommandsFor =
        system: trackId:
        let
          buildAlias = primaryAliasesByTrackId.${trackId};
          score = (scoresFor system).${trackId};
        in
        ''
          track_build_directory="build/${buildAlias}"
          mkdir -p "$track_build_directory"
          install --mode=0644 -- \
            ${score}/score.pdf \
            "$track_build_directory/score.pdf"
          install --mode=0644 -- \
            ${score}/score.midi \
            "$track_build_directory/score.midi"

          if (( $# > 0 )); then
            preview_directory="$(
              mktemp \
                --directory \
                --tmpdir="$track_build_directory" \
                .score-preview.XXXXXX
            )"
            rm --force -- \
              "$track_build_directory/score.png" \
              "$track_build_directory"/score-page{1..99}.png
            if ! lilypond \
              "$@" \
              --output="$preview_directory/score" \
              "tracks/${trackId}/score.ly"; then
              rm --recursive --force -- "$preview_directory"
              exit 1
            fi

            while IFS= read -r -d "" preview_output; do
              preview_name="$(basename "$preview_output")"
              case "$preview_name" in
                score.pdf | score.midi) ;;
                *)
                  install --mode=0644 -- \
                    "$preview_output" \
                    "$track_build_directory/$preview_name"
                  ;;
              esac
            done < <(find "$preview_directory" -maxdepth 1 -type f -print0)
            rm --recursive --force -- "$preview_directory"
          fi
        '';

      renderAppFor =
        system: applicationName: selectedTracks:
        let
          pkgs = pkgsFor system;
          application = pkgs.writeShellApplication {
            name = applicationName;
            runtimeInputs = [
              pkgs.coreutils
              pkgs.findutils
              pkgs.lilypond
            ];
            text = lib.concatMapStringsSep "\n" (renderCommandsFor system) selectedTracks;
          };
        in
        {
          type = "app";
          program = "${application}/bin/${applicationName}";
          meta.description = "Export reproducible scores into the local build directory";
        };

      renderTrackAppsFor =
        system:
        let
          canonicalApps = lib.listToAttrs (
            map (trackId: {
              name = "render-${trackId}";
              value = renderAppFor system "render-${trackId}" [ trackId ];
            }) trackIds
          );
          aliasApps = lib.mapAttrs' (
            alias: trackId:
            lib.nameValuePair "render-${alias}" (renderAppFor system "render-${alias}" [ trackId ])
          ) trackAliases;
        in
        canonicalApps // aliasApps;

      artifactAppsFor =
        system:
        let
          pkgs = pkgsFor system;
          appFor =
            name: description: runtimeInputs: text:
            let
              application = pkgs.writeShellApplication {
                inherit name runtimeInputs text;
              };
            in
            {
              type = "app";
              program = "${application}/bin/${name}";
              meta.description = description;
            };
          scriptAppFor =
            name: description: runtimeInputs: script:
            appFor name description runtimeInputs (builtins.readFile script);
        in
        {
          align-midi = {
            type = "app";
            program = "${midiAlignmentFor system}/bin/align-midi";
            meta.description = "Place score excerpts on a reference recording timeline";
          };
          "recover-${pianoRoll.name}" = {
            type = "app";
            program = "${pianoRollRecoveryFor system}/bin/recover-${pianoRoll.name}";
            meta.description = "Recover the calibrated Lost in Space piano-roll video";
          };

          "render-${pianoRoll.name}" =
            appFor "render-${pianoRoll.name}" "Export the separate piano-roll arrangement" [ pkgs.coreutils ]
              ''
                directory="build/${primaryAliasesByTrackId.${pianoRoll.trackId}}"
                mkdir -p "$directory"
                for extension in pdf midi; do
                  install --mode=0644 -- ${pianoRollScoreFor system}/score."$extension" \
                    "$directory/piano-roll.$extension"
                done
              '';

          dvc = {
            type = "app";
            program = lib.getExe pkgs.dvc;
            meta.description = "Run the pinned DVC command-line client";
          };

          verify-references =
            appFor "verify-references" "Validate reference audio against recordings.json"
              [
                pkgs.coreutils
                pkgs.ffmpeg
                pkgs.findutils
                pkgs.gawk
                pkgs.jq
              ]
              ''
                mapfile -d $'\0' metadata_files < <(
                  find tracks \
                    -type f \
                    -path '*/reference/recordings.json' \
                    -print0 \
                    | sort --zero-terminated
                )

                if (( ''${#metadata_files[@]} == 0 )); then
                  echo "No recording metadata found" >&2
                  exit 1
                fi

                reference_count=0
                for metadata_file in "''${metadata_files[@]}"; do
                  reference_directory="$(dirname "$metadata_file")"
                  while IFS= read -r asset; do
                    relative_path="$(jq --raw-output '.path' <<<"$asset")"
                    artifact_path="$reference_directory/$relative_path"
                    reference_count=$((reference_count + 1))

                    if [[ ! -f "$artifact_path" ]]; then
                      echo "Missing reference artifact: $artifact_path" >&2
                      exit 1
                    fi

                    expected_sha256="$(jq --raw-output '.sha256' <<<"$asset")"
                    actual_sha256="$(sha256sum "$artifact_path" | cut --delimiter=' ' --fields=1)"
                    if [[ "$actual_sha256" != "$expected_sha256" ]]; then
                      echo "SHA-256 mismatch for $artifact_path" >&2
                      echo "expected: $expected_sha256" >&2
                      echo "actual:   $actual_sha256" >&2
                      exit 1
                    fi

                    expected_duration="$(jq --raw-output '.durationSeconds' <<<"$asset")"
                    actual_duration="$(
                      ffprobe \
                        -v error \
                        -show_entries format=duration \
                        -of default=noprint_wrappers=1:nokey=1 \
                        "$artifact_path"
                    )"
                    if ! awk \
                      -v expected="$expected_duration" \
                      -v actual="$actual_duration" '
                        BEGIN {
                          difference = expected - actual
                          if (difference < 0) difference = -difference
                          exit difference > 0.002
                        }
                      '; then
                      echo "Duration mismatch for $artifact_path" >&2
                      echo "expected: $expected_duration" >&2
                      echo "actual:   $actual_duration" >&2
                      exit 1
                    fi
                  done < <(jq --compact-output '.assets[]' "$metadata_file")
                done

                echo "Verified $reference_count reference audio artifacts"
              '';

          fetch-youtube-audio =
            scriptAppFor "fetch-youtube-audio" "Fetch and SHA-256 verify a YouTube audio stream"
              [
                pkgs.coreutils
                pkgs.yt-dlp
              ]
              ./scripts/fetch-youtube-audio;

          fetch-file = scriptAppFor "fetch-file" "Fetch and SHA-256 verify a source file" [
            pkgs.coreutils
            pkgs.curl
          ] ./scripts/fetch-file;

          extract-audio = scriptAppFor "extract-audio" "Extract an exact audio range with FFmpeg" [
            pkgs.coreutils
            pkgs.ffmpeg
          ] ./scripts/extract-audio;

          render-audition = scriptAppFor "render-audition" "Render a LilyPond audition to PDF and MP3" [
            pkgs.coreutils
            pkgs.lilypond
            pkgs.qpdf
            (midiAuditionRendererFor system)
          ] ./scripts/render-audition;

          render-midi-audition = {
            type = "app";
            program = "${midiAuditionRendererFor system}/bin/render-midi-audition";
            meta.description = "Render a MIDI file to an MP3 audition";
          };

          stereo-compare =
            scriptAppFor "stereo-compare" "Place two audio files in the left and right channels"
              [
                pkgs.coreutils
                pkgs.ffmpeg
              ]
              ./scripts/stereo-compare;

          slow-audio = scriptAppFor "slow-audio" "Change audio tempo while preserving pitch" [
            pkgs.coreutils
            pkgs.ffmpeg
          ] ./scripts/slow-audio;
        };
    in
    {
      apps = forAllSystems (
        system:
        let
          renderAll = renderAppFor system "render-music" trackIds;
        in
        renderTrackAppsFor system
        // artifactAppsFor system
        // {
          default = renderAll;
          render = renderAll;
        }
      );

      checks = forAllSystems (
        system:
        let
          scoreChecks = lib.listToAttrs (
            map (trackId: {
              name = "score-${trackId}";
              value = scoreFor system trackId;
            }) trackIds
          );
          metadataChecks = lib.listToAttrs (
            map (trackId: {
              name = "metadata-${trackId}";
              value = metadataFor system trackId;
            }) trackIds
          );
        in
        scoreChecks
        // metadataChecks
        // {
          site = siteFor system;
          piano-roll-recovery = pianoRollRecoveryFor system;
          piano-roll-score = pianoRollScoreFor system;
          midi-alignment = midiAlignmentFor system;
        }
      );

      formatter = forAllSystems (system: (pkgsFor system).nixfmt);

      packages = forAllSystems (
        system:
        let
          scores = scoresFor system;
          aliasScores = lib.mapAttrs (_: trackId: scores.${trackId}) trackAliases;
        in
        scores
        // aliasScores
        // lib.listToAttrs (map (item: lib.nameValuePair item.id (practiceFor system item)) practice)
        // {
          mother-earth-drums-score = motherEarthDrumScoreFor system;
          blown-away-solo-photo =
            scoreSourceFor system "blown-away-solo-photo" ./tracks/e889154d-ae2d-43f0-bd2d-df87d068c0f3/drafts
              "solo-photo.ly";
          "${pianoRoll.name}" = pianoRollScoreFor system;
          lost-in-space-colleague =
            scoreSourceFor system "lost-in-space-colleague" ./tracks/b0d93aa9-c69d-4b88-8432-1588eea622fc/drafts
              "colleague.ly";
          artifacts = artifactBundleFor system;
          default = allScoresFor system;
          pdfs = pdfBundleFor system;
          site = siteFor system;
        }
      );
    };
}
