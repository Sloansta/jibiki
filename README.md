# Jibiki 字引

**English** | [日本語](README.ja.md)

A desktop reader for EPWING dictionaries that looks and feels like a printed Japanese dictionary. Look a word up in all of your dictionaries at once, then keep reading.

![Looking up 言葉 in three dictionaries at once](docs/images/lookup.png)

Jibiki is for people who read Japanese books and keep a dictionary open next to them. It was inspired by [qolibri](https://github.com/mvf/qolibri) and written from scratch in [Blood](https://github.com/anomalyco/blood).

> **Jibiki does not come with any dictionaries.** You need your own dictionaries in EPWING format.

## Features

**Looking words up**

- Searches every dictionary at once and shows the results on one page, in the order you choose.
- Understands conjugated words: 走っていた takes you to 走る.
- Accepts kanji, kana or romaji.
- Suggests words as you type, with common words first.
- Can watch the clipboard and look up Japanese words as you copy them. This is off until you turn it on.

**Reading**

- Horizontal (横書き) or vertical (縦書き) text, switchable at any time.
- Light and dark mode.
- The definition under the mouse is highlighted, so long entries are easy to skim.
- Shows the custom characters and pictures stored in a dictionary, follows its cross-references and plays its recordings.

**Browsing**

- Pick a kana on the right edge and leaf through one dictionary page by page, like the thumb index of a paper one.
- "Nearby words" opens a dictionary at the entry you are reading.

**Copying**

- Copy just the word, the whole entry or any text you select.
- Double-click selects a word and triple-click selects a line.

**Managing dictionaries**

- Point Jibiki at the folder that holds all of your dictionaries and add them in one go.
- Drag dictionaries into the order you want.

## Screenshots

| Vertical text | Dark mode, with a conjugated word |
|---|---|
| ![The entry for 読む in vertical text](docs/images/vertical.png) | ![走っていた leading to the entry for 走る in dark mode](docs/images/dark.png) |

| Browsing by kana | Managing dictionaries |
|---|---|
| ![Leafing through a dictionary from こ](docs/images/browse.png) | ![The list of dictionaries, which can be reordered](docs/images/books.png) |

The dictionaries in these pictures were made for the screenshots. 見本国語辞典 and 見本類語辞典 are short samples, and JMdict 和英辞典 was built from [JMdict](https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project) (EDRDG, CC BY-SA 4.0). They are not part of this repository.

## Download

1. Get `Jibiki-windows-x64.zip` from the [latest release](https://github.com/Sloansta/jibiki/releases/latest).
2. Right-click it, choose **Extract All**, and put the `Jibiki` folder anywhere you like. Keep the files in it together.
3. Open `Jibiki.exe`.

The app isn't signed, so Windows may show "Windows protected your PC" the first time. If you are happy to run it, choose **More info**, then **Run anyway**. It needs 64-bit Windows and a processor with AVX2, which most PCs since about 2015 have.

## Building on Windows

You need:

- Windows 11
- [Blood](https://github.com/anomalyco/blood) on your `PATH`. Jibiki was built with version 0.0.22. Blood is still changing quickly, so other versions may not work.
- Visual Studio or its Build Tools, with the C++ tools installed
- [LLVM/Clang](https://releases.llvm.org/). If Blood can't find it, set `BLOOD_CC` to the full path of `clang.exe`.

Then run:

```powershell
git clone https://github.com/Sloansta/jibiki.git
cd jibiki
powershell -ExecutionPolicy Bypass -File scripts/release.ps1
```

This makes `dist/Jibiki`, a folder you can put anywhere, and a zip of it.

To run the tests:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/b.ps1 test
```

The code has parts for macOS and Linux, but nobody has tried Jibiki on them yet.

## Getting started

1. Open Jibiki and choose **Dictionaries**.
2. Choose the folder your dictionaries are in. Jibiki also looks in the folders inside it.
3. Confirm that you want to add what it found.
4. Drag the dictionaries into your favourite order, then search.

An EPWING dictionary is a folder with a `CATALOGS` file in it. Dictionaries compressed as EPWING or ebzip (`.ebz`) can be read as they are.

| Key | What it does |
|---|---|
| `Enter` | Look the word up |
| `↑` `↓` | Move through the suggestions |
| `Esc` or `Ctrl+L` | Go back to the search bar |
| `Alt+←` | Go back to the last page |
| `Page Up` `Page Down` | Scroll |
| `Ctrl+C` | Copy the selected text |
| `Ctrl+V` | Look up the copied word |

## Known limits

- Only tested on Windows 11.
- The buttons and messages are in English.
- Browsing by kana needs a kana index. Most foreign-language dictionaries don't have one.
- In a few dictionaries that list some entries twice, "Previous page" can land a few entries off.

## Privacy

Jibiki works offline. It has no accounts, ads or tracking, and it never changes your dictionaries. Your settings stay in `%APPDATA%\Jibiki`.

## Licence

Jibiki's code is free software under the [GNU General Public License v3.0](LICENSE).

Two things in `data` have their own licences:

- `words.tsv`, the list behind the search suggestions, is built from JMdict, the property of the [Electronic Dictionary Research and Development Group](https://www.edrdg.org/), and used in conformance with the Group's [licence](https://www.edrdg.org/edrdg/licence.html). It is shared under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
- The Noto Sans JP and Noto Serif JP fonts are under the [SIL Open Font License 1.1](data/fonts/OFL.txt).
