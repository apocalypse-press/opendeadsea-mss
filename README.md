# Open Dead Sea MSS Dataset

This is the public, data-only repository for Open Dead Sea. It contains
manuscript transcriptions and published English machine-draft reading aids.
Application code, deployment configuration, and infrastructure material are
deliberately not included.

## Contents

* `data/mss/` — manuscript records and diplomatic original-language lines.
* `data/translations/` — published English machine-draft packs, their index,
  and the translation-status queue.
* `data/manuscripts.json` — catalog metadata and per-manuscript provenance.
* `data/search-metadata.json` — public browse/search metadata.

Each manuscript record identifies its source and links to the appropriate
upstream record where available. JSON is UTF-8 and is ready to use without a
site build.

## Citation and provenance

The English machine-draft dataset may be cited as:

> Open Dead Sea. (2026). *Open Dead Sea: English translation dataset of the
> Dead Sea Scrolls* [Data set]. Jesus People SF and Apocalypse Press.
> https://opendeadsea.org/

That citation is **only** for Open Dead Sea's English drafts. Cite the
original-language source named in every manuscript record separately:

* Most Hebrew, Aramaic, and included Greek wording: [ETCBC/dss](https://github.com/ETCBC/dss), based on the work of Martin G. Abegg, Jr. and collaborators.
* Designated Greek witnesses: the printed DJD edition identified in the
  record's provenance.
* ETCBC/BHSA 2021 and Macula Hebrew are lexical and reference-text-syntax aids;
  they are not the Qumran transcription and should be cited separately when
  used.

## License and attribution

See [DATA_LICENSE.md](DATA_LICENSE.md). The underlying ETCBC/dss and
ETCBC/BHSA datasets are CC BY-NC 4.0. This repository preserves their
attribution and is for research, education, and private study. Do not treat
the machine drafts as finished scholarly translations.

## Project

Open Dead Sea is a project of Jesus People SF and Apocalypse Press. The public
reading edition is at <https://opendeadsea.org/>.
