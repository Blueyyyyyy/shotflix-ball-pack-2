# ShotFlix Ballpack 2

I made 10 custom balls for Ballest of Them All.

| Deep Sea | Solar Eclipse | Koi Pond | Geode | Snow Globe |
| :---: | :---: | :---: | :---: | :---: |
| ![Deep Sea](previews/deep-sea.png) | ![Solar Eclipse](previews/solar-eclipse.png) | ![Koi Pond](previews/koi-pond.png) | ![Geode](previews/geode.png) | ![Snow Globe](previews/snow-globe.png) |

| Blacklight | Porcelain | Paper Crane | Rocket League | Pok√© Ball |
| :---: | :---: | :---: | :---: | :---: |
| ![Blacklight](previews/blacklight.png) | ![Porcelain](previews/porcelain.png) | ![Paper Crane](previews/paper-crane.png) | ![Rocket League](previews/rocket-league.png) | ![Pok√© Ball](previews/poke-ball.png) |

Pick a ball in **Customize > Local**. Select Rocket League or Pok√© Ball to see its dropdown. Open **Settings > Ball description** for the labeled lineup and descriptions.

Requires Ballest Plugin Manager 0.43.0 or newer.

Rocket League and PokÈ Ball use the selected design on the main menu, in Customize, and in races. The pack remembers your choice for each ball. Other balls with animated interiors use simpler models on the main menu. Replays and personal-best ghosts use your selected Public skin.

## Updates

### v1.1.3

- Rocket League and PokÈ Ball now use the Plugin Managerís `Cosmetics::SetBallModel` function. Each ball keeps one tile and uses the gameís own rolling and topper placement. The dropdown swaps the model when you change designs.
- Pick white, green, or orange lights for Rocket League. For PokÈ Ball, choose the original, Great, Ultra, Master, Premier, or Dive Ball. Your choices return when you restart the game.
- Adjusted the model sizes for better topper contact on Rocket League, all six PokÈ Ball designs, Geode, Blacklight, and Porcelain.

### v1.1.2

Corrected the UTF-8 spelling of Pok√© Ball in the plugin description.

### v1.1.1

Removed the laser re-equip workaround and temporary countdown model. Pok√© Ball and Rocket League now rotate when dragged in Customize. The pack retains Dive Ball and the existing design dropdowns.

The host handles finish detection and laser recovery. The pack applies no timing adjustment.

### v1.1.0

- Dive Ball joins the Pok√© Ball dropdown as the sixth design.
- Pok√© Ball and Rocket League variants use a rolling model in gameplay and restore the selected design after a laser respawn.

### v1.0.0

- Deep Sea has a glowing anglerfish lure. Solar Eclipse has a moving ring of fire.
- Two koi swim in Koi Pond. Snow falls over a village in Snow Globe.
- Geode pulses pink and purple. Blacklight has glowing neon streaks.
- Porcelain has blue dragons and gold cracks. Paper Crane opens its wings in flight and folds them on landing.
- Rocket League has white, green and orange lights. White is the default.
- Pok√© Ball includes Great, Ultra, Master and Premier designs. All five have recessed belts and raised buttons. Premier has a red belt.
- The variant dropdowns can briefly move the list or flash the Public preview when you switch designs.

## Credits

[Ball - Rocket League](https://sketchfab.com/3d-models/ball-rocket-league-2c8911aa1dcd4c53bad842f2d354dfe2) by [Jako](https://sketchfab.com/fairlight51) is licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). ShotFlix centered and scaled the model, separated the light surfaces, and added selectable emissive colors and a preview.
