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
* `offline/opendeadsea-offline.zip` — offline HTML explorer for the whole
  corpus (see below).

Each manuscript record identifies its source and links to the appropriate
upstream record where available. JSON is UTF-8 and is ready to use without a
site build.

## Offline HTML Explorer (no server required)

Download: [`offline/opendeadsea-offline.zip`](https://github.com/apocalypse-press/opendeadsea-mss/raw/main/offline/opendeadsea-offline.zip)
(12.74 MB, 12,740,559 bytes)

A single zip that lets you explore the whole Dead Sea Scrolls corpus in your
web browser with no installation, no local server, and no internet
connection. It contains:

* all 1,027 manuscripts in Hebrew, Aramaic, and Greek,
* their English translations,
* the 17 discovery sites (caves and sites),
* 36 biblical books,
* community texts,
* instant offline full-text search,
* the word lexicon (click or tap any word), and
* all 7,339 syntax diagrams.

![Open Dead Sea offline explorer showing search results for Isaiah, including the book of Isaiah, Pesher Isaiah, and a list of Isaiah manuscripts](docs/explorer-screenshot.png)

*The offline explorer running from a downloaded folder, no internet needed.*

How to use it:

1. Download the zip from the link above and unzip it. Keep the
   `opendeadsea-offline` folder together: `index.html` needs the `data`
   folder beside it.
2. Double-click `opendeadsea-offline/index.html` (or open it from your
   browser with File > Open File).

It works offline in any modern browser (Chrome, Edge, Firefox, Safari).
Because browsers block `fetch()` on `file://` pages, the JSON data is packed
into small JavaScript files that load on demand, so nothing else is needed.

Last build: Dec 28, 2026, 2:13 PM EST.

SHA-256 checksum of `opendeadsea-offline.zip`:

    9a40a452b91d7dee318455f64aa3cb0a939b947f6e52426f8c81a0c755251a18

To verify a download: `sha256sum opendeadsea-offline.zip` (macOS:
`shasum -a 256 opendeadsea-offline.zip`).

Scanned by VirusTotal on Dec 28, 2026, 5:34 PM EST: 0 of 43 engines that returned a result flagged this zip (22 timed out and 9 do not support this file type). [View the VirusTotal report](https://www.virustotal.com/gui/file/9a40a452b91d7dee318455f64aa3cb0a939b947f6e52426f8c81a0c755251a18).

The zip is a packaged reading tool for offline use; the dataset files under
`data/` remain the source data described above. The same license and
attribution apply (see below).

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

## Requesting a change, and credits

There is no account or sign-in. To request a change to an English draft, email
the editor (address on <https://opendeadsea.org/contribute/>) and include:

1. the manuscript (for example `4Q48`),
2. the line (for example `4Q48 f1:1`),
3. the issue or change request,
4. your credentials in Greek, Hebrew, and Aramaic.

Accepted changes are published in `data/translations/` and credited in
`data/credits.json` (contributor name, credentials, and each change with the
previous and new English). The same credits appear on
<https://opendeadsea.org/credits/>.

## License and attribution

See [DATA_LICENSE.md](DATA_LICENSE.md). The underlying ETCBC/dss and
ETCBC/BHSA datasets are CC BY-NC 4.0. This repository preserves their
attribution and is for research, education, and private study. Do not treat
the machine drafts as finished scholarly translations.

## Project

Open Dead Sea is a project of Jesus People SF and Apocalypse Press. The public
reading edition is at <https://opendeadsea.org/>.
