# Credits

Pokémon Polished Crystal would never have been finished without the help of many more people than just me. Please let me know if I've failed to credit anyone or if you don't want your work being used.

> **Morimoto:** Actually, at that time we had very few programmers. That wasn't just the case for Gold and Silver but for Red and Green as well. There were only about four programmers.
>
> **Iwata:** That's really a tiny number. Making a game on that scale with so few programmers would be unthinkable these days.
>
> — "[Iwata Asks – Pokémon HeartGold Version & SoulSilver Version](https://www.nintendo.co.uk/Iwata-Asks/Iwata-Asks-Pokemon-HeartGold-Version-SoulSilver-Version/Iwata-Asks-Pokemon-HeartGold-Version-SoulSilver-Version/3-Just-Being-President-Was-A-Waste-/3-Just-Being-President-Was-A-Waste--225951.html)"


## Code

* FIQ (FredrIQ) for abilities, nature-based stat changes, better AI, item and move effects, other battle engine features, and porting TPP's caught data stats screen. These include Mega Sol, the Mold Breaker overhaul, the Effect Spore sleep fix, and an initial correction to Low Kick's power.
* luckytyphlosion for performance optimizations to the game engine, and a 60FPS overworld.
* The TPP Anniversary Crystal 251 dev team for making their code publically usable (specifically: the Move Relearner, automatic box switching, Gen VI money loss, and caught data stats page code).
* Sanqui for the music player with piano roll visualization.
* ax6 for porting the xorshift+ PRNG from Prism as well as developing bsp and related patching functions originally for Prism.
* MeroMero for the in-battle color inversion code, Smeargle color code, and some move animations.
* darsh for the BSP save patch script and some bug fixes and abilities.
* kroc for the no-RTC code.
* VictoriaLacroix for the Running Shoes routine.
* ShockSlayer for fixing the InitBattleDisplay and FinalPkmnSlideInEnemyMonFrontpic routines.
* pfero for the improved GetAnimatedFrontpic routine and the BGMap0 fill-tile bug.
* Armada651 for the playable Celadon Game Corner lucky slot machine.
* tonyism for the in-battle shiny icon code.
* Tachytaenius for the ability to change the Ball a Pokémon is in.
* SadisticMystic, sinusoidal, TKOWL and Kate Dering for vanilla battle engine testing and documentation.
* ax6 and meithecatte for developing and optimizing lzcomp.
* Kurausukun and earthoul for translating battle mechanics information from the Japanese Pokémon wiki.
* vulcandth for implementing weather effects in the overworld, to include rain, lightning, snow, and sandstorm.
* vulcandth for implementing the dynamic palettes for objects in the overworld.
* vulcandth for adding compatibility to build the virtual console patches.
* vulcandth for expanded weather and lighting, overworld performance improvements, nickname options, fishing retries, dialog compression, and map reloading after save upgrades. Fixes include Low Kick's zero-weight hang and power thresholds, wild encounter abilities, link trades, Mail, battle facility records, GBC Sounds pitch slides, Fighting Dojo rematches, and NPC movement across connected maps.
* VermilionCosmos for various bug fixes and improvements (including PC cursor adjustments, the TownMap_InitFlyPossible fix, making Throat Spray work for non-damaging moves, and palette fixes after swapping Pokémon).
* Emi for the revamped summary screen.
* Emi for data and macro migrations (Evos/Attacks) and related improvements.
* Zumi for the revamped trade animation (originally for SourApple's Sour Crystal).
* rofl0r for DayCare UX improvements and small bugfixes.
* ariscop for the animated music player keyboard, audio rest handling, interrupt improvements, and removing redundant copies of Bag pocket names.
* ISSOtm for the Mt. Moon cable car cutscene, the C++ LZP compressor, decompression and graphics optimizations, memory layout cleanup, and the music player's background map transfer fix.
* aubsgp for the original fix for Trick duplicating held items, backported from PR #1388.
* ciriousjoker for using the source commit year on the title screen.
* ricccec for replacing hard-coded bank numbers in the picture loader and correcting the fourth-floor map attributes in Lavender Radio Tower.
* leo-petrucci for the Name Rater palette fix, party selection at the Goldenrod happiness rater, and item icon transparency fixes.
* CiXwOw for replacing Galarian Mr. Mime's hard-coded hatch rate with the named constant.
* TAG1Kilo, walkawayy, Penndragyn37, Phoenix (DarkPhoenix911), Super (bmwalshy), The Chosen Lalafell (ddeeringwater), and other recent contributors for smaller fixes and text tweaks.


## Music

* Mmmmmm for many music covers from RSE (including the cable car theme), DPPt, HGSS, BW, B2W2, and XY.
* FroggestSpirit for many music covers from RBY, HGSS, DPPt, and BW.
* Pum for the BW Gym Leader battle music.
* Cosmic Angel for the XY Gym Leader battle music.
* ShantyTown for the XY Power Plant and Bicycle music.
* Pigu and GACT for some battle music (used in TPP Anniversary Crystal 251).
* ShockSlayer for some Pokémon Go and Pokémon Stadium battle music.
* Monstarules for the RSE Surf music.
* TriteHexagon for the FRLG Lavender Town and Kanto wild night battle music.
* LevusBevus, GRonnoc, Cat333Pokemon, and KoolBoyMan for some music from Pokémon Prism (available in the music player).
* regen for cries of Wynaut, Leafeon, Glaceon, Sylveon, and Porygon-Z.
* mauvesea for many Gen 3+ Pokémon cries generated by the Siren WAV-to-ASM converter.


## Graphics

* Blue Emerald, solo993, Chamber, Lake, Neslug, and Pikachu25 for many sprites and icons.
* ShadowOne333, Mia, and Quichless for Paldean Pokémon sprites and animations.
* metalflygon08 for many Pokémon and trainer sprites.
* JaceDeane for the Goldenrod Museum paintings, many Pokémon and trainer sprites, the type chart notebook tiles, Prof. Ivy's overworld sprite, and map name sign borders. Overworld contributions include Hidden Grottoes, the Ilex Forest shrine, Viridian Forest trees, and Mahogany Gym floors.
* bloodless (BloodlessNS) for sprites of Buck, Maylene, Veteran♂, Mismagius (with SoupPotato), Honchkrow, Bonsly, Mime Jr., Munchlax, Galarian Mr. Mime, some variant Pikachu, Alolan Diglett, and Alolan Dugtrio.
* Kuroko Aizawa for sprites of Prof. Ivy, Looker, Cheryl, Officer♀, Aroma Lady, Artist, and Engineer.
* Gmerc for sprites of Alolan Meowth, Persian, and Exeggutor.
* SCMidna for animations of Alolan Diglett and Dugtrio, Munchlax, Unown ! and ?, and Surfing Pikachu, and the stat trainers' overworld sprites.
* Acrozz for many HGSS Pokémon palettes, and sprites and animations of Magikarp forms.
* Freeline for animations of Honchkrow and Munchlax, and the Rocket Executives' and stat trainers' overworld sprites.
* Dave.K for sprites and animations of Magmortar, Bloodmoon Ursaluna, Sneasler and Alolan Marowak.
* Megaman-Omega for some of Prism's overworld sprites.
* SourApple for many Pokémon sprites, move animations, overworld weather sprites, and the Ace Duo and Soldier sprites.
* SoupPotato for Chinchou (modified front and shiny front) and related sprite/palette contributions (see PR #1164), updated Pokémon overworld and party icons, Persian and Gengar sprite updates, and move and status animations.
* flempa for some Pokémon sprites and move animations and for Galarian Articuno and Galarian Zapdos animations.
* ShockSlayer for the Gen 1 and 2 mini icons and for Yellow's overworld sprite.
* Scarlax for sprites and animations of Ambipom, Electivire, Rhyperior (edited sprite by Egg3ggEgg), Magnezone (palette by BloodlessNS, backpic by SoupPotato), Galarian Moltres, Galarian Rapidash, Hisuian Typhlosion, Hisuian Sneasel, Paldean Tauros, and many other Pokémon animations.
* ShadowOne333 for sprites and animations including Gengar (front and back), Alolan Grimer (back), Hitmonchan (front and back), Raichu (plain front), Suicune (back), the Alolan/Galarian/Hisuian mini icons, many new Pokémon animations, and Chris's overworld sprites.
* Avoman for Galarian Slowpoke's sprites and Crys's back sprite.
* octorox for Galarian Rapidash and Galarian Slowking's backpics.
* Cure for front sprites of Ursaluna, Hisuian Growlithe, and Hisuian Arcanine.
* mauvesea for sprites and animations including Leafeon (back), Hisuian Arcanine, Hisuian Growlithe (animation and back sprite), Alolan Raticate (back), Alolan Rattata (back), Alolan Sandshrew (front, back, animation), Galarian Slowbro (back), Paldean Wooper (back), the Pokédex icon and overworld sprite, Crys's fishing sprites and DJ Mary's overworld sprite.
* mauvesea for the sideways stairs, horizontal bridge tiles, and shading on the coastal tetrapods.
* ShadowOne333 for Hitmonchan's and Gengar's front sprite and animations, and back sprites of Hitmonchan, Gengar, Suicune, and Alolan Grimer.
* ShadowOne333 and mauvesea for Annihilape's and Alolan Sandslash's front and back sprites.
* FrenchOrange for Ruins of Alph tiles, the Boarder and surfing Pikachu overworld sprites, tweaks to the female Officer sprite, and the Firebreather overworld sprite in combination with Pokémon Prism's design.
* spritershawn for sprites of Red, Blue, and Green.
* isamuakai01 for sprites of Steven and Cynthia.
* Maddalena for sprites of Imakuni and the Ghost.
* Nuuk for the sprite and animation of Farigiraf.
* Dave.K for Bloodmoon Ursaluna sprites and animation.
* timkun55 for the animated charcoal kiln fire tiles and Cianwood Gym sluice tiles.
* Cesare_CBass for the Pokegear icon.
* EeveeEe1999 for 8th gen menu icons and Lickilicky and Galarian Slowking animations.
* trainerlass for sprites of Galarian Slowpoke and Slowbro, and Crys's back sprite.
* Luna for sprites and tiles, including Johto's Pokémon Center and Poké Mart roofs and most of the cable car station graphics adapted from RSE.
* Sage Deoxys for sprites of Dudunsparce and Galarian Mr. Mime.
* Egg3ggEgg for sprites of Wyrdeer and Kleavor.
* SteppoBlazer for Flying and Surfing Pikachu's mini icons.
* Twilir for Lyra's back sprite.
* Danny-E for Lorelei's sprite.
* Nic7C5 for Yellow's sprite.
* Emi Monserrate for Piers' sprite.
* Kage for Walker's sprite.
* Pyro for Tamer's sprite.
* Constantine for Nurse's sprite.
* Paps for Twins' sprite.
* coraldev for the sailboat sprite, rowboat and sakura petal tiles, and Rugged Road's arid grass color.
* MissingNo. Studio for Farigiraf's mini icon.
* lilbluedemon for some bridge tiles.
* Th3Element05 for water tile animations in Kanto and caves.
* WhoaMan for some MICR font characters.
* BettyNewbie for elements of Green's sprite (combined with spritershawn's by me).
* Fo0xerz for Lawrence III's sprite (devamped by me).
* LilHospital for Larry's sprite (devamped by me).
* Bronzeswagger for the Grunt♂ and Grunt♀ sprite palettes.
* SteppoBlazer, bloodless, and JaceDeane for Kiyo's sprite.
* ShadowOne333 and JaceDeane for Jessie & James' sprite.
* Mmmmmm, bloodless, and Kuroko Aizawa for help with Valerie's sprite.
* Kuroko Aizawa, bloodless, and metalflygon08 for help with Pikachu's sprites.
* jpmac26 for editing the Pokémon Center signs and fixing a typo.


## Content

* Luna for the shared universe of Red++ and Pokémon Christmas, including Shamouti Island and Ecruteak Shrine.
* Pia Carrot for Valencia Island and Route 49 from Pokémon Orange.
* Acrozz, Ruvaldak, Serious Senator, and WorldsBoss for trainer and NPC dialog.
* ShockSlayer for Eusine's losing text.
* Hello for correcting composers in the music player.
* Salamandar for Battle Tower sets.
* Drayano and AphexCubed for many non-Faithful adjusted base stat distributions.
* CensoredHarp for starting the late-game trainer rebalance, Bit for most of the team changes, and NickF56 for refining and submitting them in PR #1300 and adding Bloodmoon Ursaluna sets to the Battle Tower and Battle Factory.
* Rev3lation (KohKaiSern) for the FAQ and Windows build instructions, encounter data and sign corrections, Galarian Weezing's Hyper Beam compatibility, and Professor Elm's Pokérus explanation.
* ricccec for moving the Pokémon Journal about Cynthia to Goldenrod Museum.
* Rik Smeets (rik-smeets) for correcting the Ilex Forest Trainer Tips text.


## Special Thanks

* yenatch, kanzure, Pikalax, iimarckus, and everyone else who's contributed to disassembling Pokémon Crystal.
* Luna for her inspiring Red++ ROM hack, and help on Skeetendo.
* Crystal_ for his in-depth RBY/GSC mechanics research, and help on /r/PokemonROMhacks.
* Tauwasser, comet, and other members of Skeetendo for help and advice.
* Satoshi Tajiri, Game Freak, and Nintendo for creating Pokémon Crystal in the first place.
