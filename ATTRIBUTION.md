# Attribution

## Upstream code

oLd_pZ Forever - Traduzione Italiana is a fork of **WoW Forever Japanese** by **Zyaga**
(https://github.com/zyaga/wow-forever-japanese), released under GPL-2.0-or-later, taken at commit
`1578af4b5bffffbe3d89d729ef769e068511d425` (1578af4b). Its addon architecture, data pipeline, tests and
documentation are reused and modified here under the same license. Its Japanese translations are not part of
this project: no Japanese text ships. This credit claims no support from the upstream author.

## Translators (0 tags, as recorded in data/)

No hand-written Italian translation ships yet.

## Lineage

WoW Forever Japanese's addon code descends, as its own credits state, from these earlier addons (GPLv2,
CurseForge):

1. **WoWpoPolsku-Quests** (Platine, wowpopolsku.pl): the addon architecture the later forks used.
2. **Classic Quest Chinese Translator** (luckycat_tv) and **Tooltips Translator - Chinese** (qqytqqyt).
3. **Classic Quest Japanese Translator** (Crynok / Zyaga) and **Classic Tooltip Japanese Translator** (Zyaga):
   addons for WoW Classic.

## English source text

The English text in `data/english/` is Blizzard Entertainment's. It is kept to align and hash the
translations and is never shipped in the addon. It was read from the Forever client's own tables and quest
cache, the Classic Era quest cache, wago.tools DB2 exports (`ItemSparse`, `SpellName`), and:

- pfQuest (`db/enUS/quests.lua`, https://github.com/shagu/pfQuest), under the MIT License (below);
- the VMaNGOS world database (https://github.com/vmangos/core, release `db_latest`, snapshot `db-13b49dc`),
  GPL-2.0: quest progress and completion text, gossip and book pages.
- forever-vo (https://github.com/quinn-dougherty/forever-vo), under the MIT License (below): quest progress
  and turn-in text and NPC greetings that players of the Forever client recorded with its addon and sent in.
- the Japanese WoW Forever project this repository descends from (a pinned clone, see
  `pipeline/upstream-source.txt`): quest, gossip, objective and book English that our own scans
  lacked; never its Japanese text.
- the same project's voice speakers table (`data/voice/speakers.jsonl` and `profiles.jsonl` at commit
  `00ed4ac` and `4f6768e0`, rows with the source `wow-forever-japanese@<commit>`): which NPC says a quest line, and the race and
  gender of the NPCs the VMaNGOS database lacks. Its speakers come in part from its own Collector sends and in
  part from DonData (https://github.com/WoW-Forever-Addons/dondata, at commit `3bc0509`): `Data/ATT_Quests.lua`,
  derived from AllTheThings' Forever database (https://github.com/ATTWoWAddon/AllTheThings), under the MIT
  License (below), and `Data/Extra_Quests.lua`, DonData's own, under GPL-3.0. Only quest ids and creature ids
  were taken; no text and no code of those files is part of this repository or the addon.

## pfQuest license

> MIT License
>
> Copyright (c) 2017-2021 Eric Mauser (Shagu)
>
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
> associated documentation files (the "Software"), to deal in the Software without restriction, including
> without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the
> following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or substantial
> portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT
> LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO
> EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
> AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE
> OR OTHER DEALINGS IN THE SOFTWARE.

## AllTheThings license

> MIT License
>
> Copyright (c) 2026 AllTheThings WoW Addon
>
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
> associated documentation files (the "Software"), to deal in the Software without restriction, including
> without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the
> following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or substantial
> portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT
> LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO
> EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
> AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE
> OR OTHER DEALINGS IN THE SOFTWARE.

## forever-vo license

> MIT License
>
> Copyright (c) 2026 Quinn Dougherty
>
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and
> associated documentation files (the "Software"), to deal in the Software without restriction, including
> without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
> copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the
> following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or substantial
> portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT
> LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO
> EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN
> AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE
> OR OTHER DEALINGS IN THE SOFTWARE.

## Blizzard's Italian text

Most of the Italian this addon ships is not a translation of ours. It is the work of
Blizzard Entertainment (testi ufficiali itIT): the Italian of the retail World of Warcraft client,
read from its client tables (GlobalStrings, Faction, ItemSparse, Spell, ChrClasses, ChrRaces) through
wago.tools DB2 exports, and kept only where the retail English is the English Forever shows
(`wfj import official`). Its lines carry the provenance class `official`. Retail builds read: `12.1.5.70448`.

NPC names the client tables lack are Blizzard's Italian as Wowhead's Italian tooltips show it
(`make creature-official`, ADR-103): only the creature id and its name, read on `2026-10-21`.

## This project

oLd_pZ Forever - Traduzione Italiana ships its own code and translations under GPL-2.0-or-later (see
`LICENSE`); every translated line keeps its provenance in `data/` (`provenance.translator`, or the model that
drafted it). The English text in `data/english/` is Blizzard Entertainment's and is not licensed by this
project. Details: `docs/legal/licensing.md`.
