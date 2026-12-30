# Pokémon Polished Crystal

This is a custom Pokémon game based on [the Pokémon Crystal disassembly](https://github.com/pret/pokecrystal).

My goal is to create what the title says: an improved, polished version of Pokémon Crystal. It fixes bugs, takes into account the official game changes since 2001, and adds some new ideas of my own. Many features restore what was removed from R/B/Y, or original to HG/SS.

I've had vague plans to make a Pokémon game for years. I'm very impressed by the effort that's gone into disassembling Pokémon Crystal and making the code so well-organized. Thanks to making it open-source (and to the ROM hackers that inspired me), I'm finally making this game a reality.

> There are many ways to create games but the way we work at Game Freak may be a little different from other companies. That is, we constantly change and tweak what we have come up with. To make a fun game even more fun and polish it up, we take what we have made and start thinking about it from scratch. And to make the game the most fun to play we make endless changes and tweaks no matter how long it takes. It may not be the best way, but I think these tweaks are important to make our games fun and better.
>
> — Junichi Masuda, "[HIDDEN POWER of masuda No. 7](https://www.gamefreak.co.jp/blog/dir_english/?p=21)"

## Download and Play

**[Download the latest official release](https://github.com/Rangi42/polishedcrystal/releases/latest)**

For v3.3.0, download `polishedcrystal-3.3.0.gbc` or `polishedcrystal-faithful-3.3.0.gbc`. See the [FAQ](FAQ.md#which-file-do-i-need-to-play) for help choosing a file.

**Upgrading to v3.3.0?** Even [v3.2.3](https://github.com/Rangi42/polishedcrystal/releases/tag/v3.2.3) saves need to be patched. Save near the stairs on the second floor of a Pokémon Center in your old game, back up your save, and use the [Polished Crystal Save Patcher](https://fellowship-of-the-roms.github.io/polished-save-patcher/) on a copy.

## What’s New in v3.3.0

Here are some highlights since [v3.2.3](https://github.com/Rangi42/polishedcrystal/releases/tag/v3.2.3) (December 12, 2025).

- **A fourth player character**, Krys, based on the prototype design for Kris.
- **New places to visit**, including a cable car from Route 3 to Mt. Moon Square and a zoo and aquarium in Fuchsia City.
- **Daily weather changes** in parts of Johto and Kanto, and drifting cherry blossoms in Cherrygrove City and Cherrygrove Bay.
- **Fossil revival in Johto** at the Ruins of Alph Research Center.
- **New menu options** for nicknaming Pokémon and fishing again when nothing bites. Hidden Power’s type now appears on the summary screen and in battle.

See the [full changelog](CHANGELOG.md) for more additions, changes, and bug fixes. It contains spoilers.

## Features

A full list of features is in [FEATURES.md](FEATURES.md). Some highlights:

- **289 Pokémon species**, including some new evolutions, plus **56 cosmetic forms** (e.g., Magikarp patterns, Pikachu Fly/Surf, Arbok patterns, Unown Forms) and **46 variants** (Alolan, Galarian, Hisuian, etc.)—for a total of **391 unique Pokémon**.
- **73 new moves** (72 on faithful builds), **75 TMs**, and **31 move tutors**.
- Modern mechanics, such as the **Fairy type**, **Physical/Special split**, **Natures**, **Abilities**, and more.
- **Unlimited TMs** and quality-of-life features like **Running Shoes** and continuous **Repel**.
- **New/Revamped Maps**: Some from R/B/Y, some devamped from HG/SS, plus original locations.
- **New Characters** including Lorelei and Agatha (R/B/Y), Lyra and the Team Rocket Executives (HG/SS), and others.
- **More Post-Game Content**: Gym Leader rematches, a new event after battling Red, and more.
- **Improved Level Curve** with steadily increasing challenges.
- **Music and Graphics** devamped from newer generations.

## Discussion

If you have questions or comments, please check or post on any of these sites. (Read the [FAQ](FAQ.md) first if you have general questions!)

- [Discord](https://discord.gg/ZK5pqK8)
- [Skeetendo](https://web.archive.org/web/20220627062005/https://hax.iimarckus.org/topic/6874/) (archived)
- [PokéCommunity](https://www.pokecommunity.com/threads/pok%C3%A9mon-polished-crystal-update-3-1-1.373172/)
- [Romhack.me](http://web.archive.org/web/20170707132857/http://www.romhack.me/polishedcrystal/wall) (archived)
- [/r/PokemonROMHacks](https://www.reddit.com/r/PokemonROMhacks/comments/51kbcn/pok%C3%A9mon_polished_crystal_200/)
- [Nuzlocke Forums](https://www.tapatalk.com/groups/nuzlocke_forum/pokemon-polished-crystal-t10306.html)
- [Pokémon Hackers Online](https://web.archive.org/web/20190918182554/https://www.pokemonhackersonline.com/showthread.php?t=15811) (archived)

Additional resource:

- [PolishedDex](https://www.polisheddex.app/) — An online companion for Polished Crystal. PolishedDex provides a searchable Pokédex, move list, item list, locations, abilities, special events, and a team builder. It also includes a FAQ and links to the official ROM releases, making it a convenient reference while playing.

## Screenshots

<picture><source media="(prefers-reduced-motion: reduce)" srcset="screenshots/title-screen.png"><img src="screenshots/title-screen.gif" alt="Polished Crystal v3.3.0 title screen"></picture>
![which-photo](screenshots/which-photo.png)
![running-shoes](screenshots/running-shoes.png)
![town-map](screenshots/town-map.png)
  
![lyra](screenshots/lyra.png)
<picture><source media="(prefers-reduced-motion: reduce)" srcset="screenshots/cherrygrove-city.png"><img src="screenshots/cherrygrove-city.gif" alt="Cherry blossoms falling in Cherrygrove City"></picture>
![pokemon-center](screenshots/pokemon-center.png)
![bag](screenshots/bag.png)
  
![oaks-aide](screenshots/oaks-aide.png)
![move-tutor](screenshots/move-tutor.png)
![moss-rock](screenshots/moss-rock.png)
![rich-boy](screenshots/rich-boy.png)
  
![tm43](screenshots/tm43.png)
![game-corner-prizes](screenshots/game-corner-prizes.png)
![goldenrod-move-tutor](screenshots/goldenrod-move-tutor.png)
![eviolite](screenshots/eviolite.png)
  
![wonder-trade](screenshots/wonder-trade.png)
![ecruteak-shrine](screenshots/ecruteak-shrine.png)
![cowgirl](screenshots/cowgirl.png)
<picture><source media="(prefers-reduced-motion: reduce)" srcset="screenshots/olivine-city.png"><img src="screenshots/olivine-city.gif" alt="Waves at the Olivine City docks"></picture>
  
<picture><source media="(prefers-reduced-motion: reduce)" srcset="screenshots/cable-car.png"><img src="screenshots/cable-car.gif" alt="Riding the cable car from Route 3 to Mt. Moon Square"></picture>
![team-rocket](screenshots/team-rocket.png)
![steelix](screenshots/steelix.png)
![custom-map](screenshots/custom-map.png)
  
![ice-rock](screenshots/ice-rock.png)
![hex-maniac](screenshots/hex-maniac.png)
![route-45](screenshots/route-45.png)
![summary](screenshots/summary.png)

![leppa-berry](screenshots/leppa-berry.png)
![regional-forms](screenshots/regional-forms.png)
![move-reminder](screenshots/move-reminder.png)
<picture><source media="(prefers-reduced-motion: reduce)" srcset="screenshots/moves.png"><img src="screenshots/moves.gif" alt="Dratini’s Summary screen showing the details of its four moves"></picture>
  
<picture><source media="(prefers-reduced-motion: reduce)" srcset="screenshots/sylveon-moonblast.png"><img src="screenshots/sylveon-moonblast.gif" alt="The moon rises as Sylveon uses Moonblast"></picture>
![togetic-dazzling-gleam](screenshots/togetic-dazzling-gleam.png)
![aerodactyl-fossil](screenshots/aerodactyl-fossil.png)
![cerulean-city](screenshots/cerulean-city.png)
  
![celadon-city](screenshots/celadon-city.png)
<picture><source media="(prefers-reduced-motion: reduce)" srcset="screenshots/weather.png"><img src="screenshots/weather.gif" alt="Rain falling at the Lake of Rage"></picture>
![viridian-forest](screenshots/viridian-forest.png)
![mismagius](screenshots/mismagius.png)
  
![fighting-dojo](screenshots/fighting-dojo.png)
![silph-co](screenshots/silph-co.png)
<picture><source media="(prefers-reduced-motion: reduce)" srcset="screenshots/stormy-beach.png"><img src="screenshots/stormy-beach.gif" alt="Rain and a flash of lightning at Stormy Beach"></picture>
![rock-tunnel](screenshots/rock-tunnel.png)
  
![safari-zone](screenshots/safari-zone.png)
![soul-house](screenshots/soul-house.png)
![cinnabar-island](screenshots/cinnabar-island.png)
![seafoam-islands](screenshots/seafoam-islands.png)
