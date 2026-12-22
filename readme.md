# In The Groove 3 Encore
![In The Groove 3 Encore](https://repository-images.githubusercontent.com/364060976/dc3b16c2-dfa5-4142-b758-2ffda0cce40b)

## About:
What was once an essentially-finished "beta" release of the official ITG3 theme, originally made for OpenITG by Lightning and ported by AJ Kelly, is now taken over/altered by me *(DarkBahamut162)* to work with **all major SM5 versions/forks** with many new bells and whistles.

This theme is blue-based, sleek, and full of neon outlines that glow - probably one of the most visually striking themes available. A true tribute to the best rhythm game Konami killed.

Its sources have been displayed further down below.

## Supported Engine Versions:
<span title="Fully Functional">🟢</span> **Project OutFox**** *(all)*<br>
<span title="Fully Functional">🟢</span> **ITGmania** *(all)*<br>
<span title="Not Functional">🔴</span> **StepMania 5*** *(~5.0.4)*<br>
<span title="Functional (some critical features missing in engine)">🟡</span> **StepMania 5*** *(5.0.5+)*<br>
<span title="Fully Functional">🟢</span> **StepMania 5*** *(5.0.11+)*<br>
<span title="Not Functional">🔴</span> **StepMania 5.1.0a*** *(aka 5.2)*<br>
<span title="Functional (some critical features missing in engine)">🟡</span> **Etterna*** *(other)*

\* **.mp4** files might not play correctly. This theme utilizes those. Make sure the engine is new enough to display those properly.<br>
** On version **0.4.17** to **0.4.18.1**, one might need to switch one's **VideoRenderer** to **OpenGL** as **GLAD** breaks the graphics after playing one round.

## Theme & Engine Version Check:
ITGmania is the only engine that enables version checking.<br>
The **Theme Version Check** requires **HttpAllowHosts** to have "**,api.github.com**" listed inside **Save/Preferences.ini**.<br>
This needs to be done by hand as the engine forbids automatic addition for security reasons.

The **Theme/Engine Version** can be displayed in the following colors:<br>
🟢 The version is **current**<br>
🟡 The version has been updated **within the same day / within the same minor version**<br>
🔴 The version is outdated by **more than a day / at least one minor version**<br>
⚪ The version **can't be checked** *(default if not using ITGmania)*

## ScreenDownload
Another **ITGmania Only** Feature.<br>
This needs **two prerequisites** to enable:
  - "**,stepmaniaonline.net**" needs to be in **HttpAllowHosts** inside **Save/Preferences.ini**.<br>

This screen can be accessed through **ScreenTitleMenu** as an additional option to select.<br>
Within this screen, one can then search/select/download packs from **Stepmania Online**.

## Other:
Since this theme is being updated periodically: Clone or download it with **GitHub Desktop** or similar ways.<br>
If anything broke or isn't working correctly, please report it **ASAP** via GitHub Issues [here](https://github.com/DarkBahamut162/itg3encore/issues) so it can be fixed as soon as possible.

## Theme Additions:
Most additional features have been moved to an additional **Theme Options** menu within **Options**. They are as follows:

<details><summary><b>Global</b> <i>(click to expand)</i></summary>

- **EncoreThemeMode:**
Switch between **Encore Normal *(Light Mode)*** and **Encore Final *(Dark Mode)*** mode
- **EnableGrooveStats:**
Enable the use of **GrooveStats**
  - **GrooveStatsLauncher** needed if not on **ITGmania**
- **ExperimentalProfileLevel:**
Enable the Experimental Profile Leveling System
  - **Differentiates** between **GameModes** and **Styles**
  - **EXP** gained through **Cleared Songs**
    - **EXP** is calculated through the Song's **SPS-Level** and the **Player's Percentage Score**
      - **MusicRate** and **SongLength** are part of the equation
- **KeyboardEnabled:**
  - **Extra features** requiring special keys like **CTRL** or **SHIFT** might be moved to **SELECT** if disabled
    - Some other **controls** might have **changed** if enabled/disabled!
- **MouseEnabled:**
Enables MouseControls wherever possible *(CustomSelections & MusicWheel Only)*
- **ShowClock:**
Shows **current time and date** on most/all menus
- **SLFavorites:**
Activate ability to favorite songs like in SL
  - Hold **SELECT** and press **UP** to un/favorite *(in StepMania/ITGmania/Etterna)*
  - Hold **SELECT** and press **DOWN** to un/favorite *(in OutFox because it uses the upper config for OF Favorites)*
- **TrueRounds:**
**Rounds/Lengths** will be adjusted if the **StepChart's Length** is shorter than the **Song's Length**
- **UseStepCache:**
Activate StepCache to use the chart's data for more accurate values or enable other features requiring it *(cached values are listed further down)*
- **UseStepCacheQuickload:**
Compress everything already cached to lessen process load
</details>

<details>
  <summary><b>ScreenTitleMenu</b> <i>(click to expand)</i></summary>

- **Allow Battle/Marathon/Survival/Fitness/Jukebox/Edit/Share/Records:**
Ability to **enable/disable** certain **options** within **ScreenTitleMenu**
- **AllowSelectProfile:**
Ability to add **ScreenSelectProfile** after **GameMode Selection**
</details>

<details>
  <summary><b>ScreenTitleJoin</b> <i>(click to expand)</i></summary>

- **AutoPlayMode:**
Ability to **AutoSelect** the **PlayMode** when in **ScreenTitleJoin**
</details>

<details>
  <summary><b>ScreenSelectStyle</b> <i>(click to expand)</i></summary>

- **AutoStyleDance/Groove/Solo/Pump/Smx/BeMu/Beat/PoMu/Popn/Techno:**
Ability to **AutoSelect** the **Style** to skip **ScreenSelectStyle/ScreenSelectNumPlayers**
</details>

<details>
  <summary><b>ScreenSelectNumPlayers</b> <i>(click to expand)</i></summary>

- **AutoBattle:**
Ability to **AutoSelect** the **BattleMode** to skip **ScreenSelectNumPlayers**
</details>

<details>
  <summary><b>ScreenSelectMusic</b> <i>(click to expand)</i></summary>


- **MusicWheelStyle:**
Ability to change **Wheel Behavior** between **ITG** and **IIDX**
- **ShowBPMDisplayType:**
Ability to change the BPMDisplay type
  - **DisplayBPM** displays the **set BPM** of the **Song** *(including ???s)*
  - **ActualBPM** displays the **minimum & maximum BPMs** of the **Song** *(excluding ???s)*
  - **CalculatedBPM** displays the **true minimum & maximum BPMs** of the **Song** outside of Speed Ups
    - More accurate when using **StepCache**!
- **ShowCalculatedDifficulties:**
Show the calculated Difficulty of the currently selected stepchart
  - The **highest value** will be displayed alongside the original difficulty *(OG)*
    - **DB9** *(average steps per second)*
    - **SPS (StepCache Only)** *(median steps per second per steps)*
- **ShowCalculatedDifficultiesOnly**
Choose if the calculated difficulty should be displayed with or without the original difficulty
- **CalculatedDifficultiesDecimals**
Change the number of decimals for the calculated Difficulty
- **DanceDifficultyType:** *(GameMode Dance Only)*
Switch between **Old DDR/ITG & DDR X-SCALE** difficulty ranges
- **ShowGrade:**
Shows the **grade** of the **currently selected stepchart**
- **ShowGraph:**
Shows the **graph** of the **currently selected stepchart** *(VerticalScreen & WideScreen Only)*
- **ShowHasLua:**
Shows if song **has anything lua** related (no matter if BG, FG or both)
- **ShowLamps:**
Shows the **Clear Lamp** of the **currently selected Steps**.
- **ShowMODDisplay:**
Switches back and forth between the stepchart's BPMs and the player's current mod speed 
- **ShowOrigin**
Switches back and forth between the song's Artist and the song's Origin *(only if Origin Value has been set)*
- **ShowPackClears:**
Displays amount of clears for songs/steps when selecting a song pack
- **ShowPlayerSteps:**
Shows **Steps** done per Player during session
- **ShowRounds/Length:**
Shows either **amount of rounds** or **length specification** during song selection
  - Will be adjusted if **TrueRounds** is enabled
- **ShowSessionTime:**
Shows **Session Time** and **Time Played** per Player
- **ShowStepCounter:** *(StepCache Only)*
Shows **total step quantification amounts** (might be useful especially for BEMU/POMU, including scratches and foots)
- **ShowSongTime:**
Shows **Song Time** within **Banner Display**.
  - Shows **True Seconds** per player as well according to selected **StepChart**
    - More accurate when using **StepCache**!
- **ShowTechCounter:** *(ITGmania Only)*
Shows stepchart's Techniques
  - If *both Counters* have been enabled, **both switch between one another** like *BPMDisplay* and *MODDisplay*
</details>

<details>
  <summary><b>ScreenPlayerOptions</b> <i>(click to expand)</i></summary>

- **SplitOptions:**
Ability to **split** the **PlayerOptions** into categoties
</details>

<details>
  <summary><b>ScreenGameplay</b> <i>(click to expand)</i></summary>

- **AddScrollSpeed:**
Add **Scrolls & Speeds** according to the selected **StepChart**
- **AnimatePlayerScore:**
Have the Player Score animate instead of instantly updating
- **AnimateSongTitle:**
Have the Song Title scroll during GamePlay *(not possible on d3d)*
- **ShowSeconds**
Ability to show current Seconds during GamePlay
  - More accurate when StepCache is enabled
- **ShowSpeedMod:**
Ability to show current Speed and Mod during GamePlay. Also enables modifying said speed mods during GamePlay
  - Hold **SELECT** and press **LEFT**/**RIGHT** or press either EffectButtons on their own
</details>

<details>
  <summary><b>ScreenEvaluation</b> <i>(click to expand)</i></summary>

- **Recolor:**
Recolor Judgments & Banner Frame
- **ShowColumnGrades:**
Shows Grades per Column
- **ShowOffset:**
Shows **earlies** and **lates** of any timing window **during evaluation** excluding misses but including perfects *(0ms)*
  - Ability to **switch** between **multiple Graph Views**
    - Life/Flare Graph
    - Judgment Dotted *(Added)*
    - Judgment Lined *(Added)*
- **ShowOffsetGraphics:**
Shows **Error & Judgment** Graphics close to the shown **earlies** and **lates**
- **ShowPercentage:**
Shows **Percentage** of the current score if the **ScoreType** isn't **Percent**
- **ShowSurvivedTime:**
Shows **Survived Time** out of **Total Time** if failed between **LifeGraph** and **ComboGraph**
  - If cleared, only shows **Total Time** instead
</details>

<details>
  <summary><b>ScreenSummary</b> <i>(click to expand)</i></summary>

- **ShowSummary:**
Shows **songs played and their stats** after going back to title screen
  - Shows more if **ShowOffset** has been enabled
- **ShowSummarySummary:**
Shows the **session's overall performance**
  - **At least two rounds** need to be played for this to show
</details>

---

# Sources:

[In The Groove 3 (OpenITG)](https://github.com/openitg/itg3theme)
---

**Description:** Theme by Lightning designed as a tribute to the best rhythm game Konami killed.

**Date:** Mar 27th 2011 - Jun 18th 2018

---

[In The Groove 3 (StepMania 5)](https://github.com/JoseVarelaP/itg3-sm5-revival)
---

**Description:** A revival of the ITG3 theme for StepMania 5

**Date:** Mar 27th 2011 - Jan 20th 2021

---

[In The Groove 3 Encore (OpenITG)](https://www.indiedb.com/games/in-the-groove-3/downloads/in-the-groove-3-r35)
---

**Description:** In The Groove is a dance and rhythm video game, it enters the simulation category inspired by Dance Dance Revolution. Add new forms of games, skins, options, etc.

**Date:**  Jan 7th 2018

---

[In The Groove 3 Encore Final (OpenITG)](https://www.youtube.com/watch?v=n1HvKWturOI)
---

**Description:** ?

**Date:** April 8th 2018

---

# Changes:

I could have actually forked it but I didn't. My reasoning was that it wasn't going to be ITG3 anymore but it was being turned into ITG3Encore (something else while starting off using the same code).

### What has been done so far:

<details>
  <summary><b>Overall</b> <i>(click to expand)</i></summary>

* All **cmd()** transformed to **function(self)**
* All **LoadActor()** transformed to **Def.\***
* Added most **Final Encore Theme** stuff while adding/adjusting a few other things
* Fixed **Legacy Online Mode** *(I think?)*
* Fixed **Fitness/Workout**
* Actually fixed **Battle/Course Mode** (Battle/Rave, Marathon & Survival Mode)
  * Fixed/Better **Song List**
  * Displays **_panes** & **StepArtists** and correctly calculate their difficulty color
  * Fixed **LifeMeterBar/LifeMeterTime** *(except for Marathon Mode?)*
  * Added **LifeMeterBattery** for Courses with Lives
    * Looks and functions similar to **Pump It Up Pro 2**
  * Re-Added stuff in **Course Mode**
    * **SongTime** & **HasMods**
    * **RemainingTime** & **DeltaSeconds**
    * Forced implementation of **NoteSkin** via ApplyGameCommand
    * Forced implementation of **SpeedMods** if GamePlay is in Oni mode
</details>

<details>
  <summary><b>ScreenTitleMenu</b> <i>(click to expand)</i></summary>

* Shows **ProductFamily** & **ProductVersion**
* Shows **ThemeVersion**
* Shows **StepCacheVersion** *(when StepCache enabled)*
* Shows **Current Game Mode** and **Current Style**
  - May also show **AutoPlayMode** and **AutoStyle** and **AutoBattle** depending on Screen & Settings
    - **AutoStyle** overwrites **Current Style**
* Shows total amount of playable **Single/Double Songs/Courses** in current **GameMode/Style** *(if supported)*
</details>

<details>
  <summary><b>ScreenSelectStyle</b> <i>(click to expand)</i></summary>

* Shows **Current Style/BattleMode**
* Added ability to switch between:
  * **Game Mode Styles** *(hold select and press left/right)*
  * **Rave and Battle Mode** *(hold select and press up/down)*
</details>

<details>
  <summary><b>ScreenSelectMusic</b> <i>(click to expand)</i></summary>

* Shows **TimingData** and **"GrooveRadar"**
* Shows **TOTAL** and **STEPS** NoteCounter of currently selected Song's Difficulty
* Shows **Flare Level** and **Flare Progress**
* Shows **StepCounter** *(when StepCounter & StepCache enabled)*
* Shows **TechCounter** *(when TechCounter enabled | ITGmania Only)*
* Shows **Player Avatar** *(Project OutFox AND WideScreen Only)*
* Shows **Player's Level & EXP** over Player's Username *(when ExperimentalProfileLevel enabled)*
* Shows **Session Time & Player's Time Played** *(when ShowSessionTime enabled)*
  - **Session Time** starts upon first entry of **ScreenSelectMusic**
* Shows **HighscoreList** by holding **CTRL** (if KeyboardEnabled | otherwise **SELECT**)
  - **Left CTRL/SELECT** for **Player 1** / **Right CTRL/SELECT** for **Player 2**
* Shows **Player's MODDisplay** *(when ShowMODDisplay enabled)*
  - Switches back and forth between **BPMDisplay** and **MODDisplay**
  - Press **EffectDown** to **lower current SpeedMod**
  - Press **EffectUp** to **raise current SpeedMod**
  - Hold **Select** & press **EffectDown/Up** to **change current SpeedType**
* Shows **Song's Origin** *(when ShowOrigin enabled & if Song has Origin)*
  - Switches back and forth between Song's **Artist** and its **Origin**
* Show **Pack Clears**
  - Displays amount of clears for songs/steps when selecting a song pack
* Shows **Player's NoteGraph** *(when ShowGraph enabled)*
* Shows **CDTitle** next to the banner frame *(VerticalScreen/WideScreen Only & if Song has CDTitle)*
* Shows various indications between **Artist** and **BPM** line:
  * **Autogen**
  * **HasLua**
  * **HasLyric**
  * **HasNoKeysounds** & **ContainsNullMeasure** *(BE-MU / PO-MU Mode Only)*
  * **HasVideo**
  * **Rounds/Length specification**
* Updates **BPMs** and **TIMEs** according to **Current Music Rate**
* Add ability to switch between **Single** and **Double** *(1 Player Only)*
  * Hold **SHIFT** and press **1** or **2** *(only if KeyboardEnabled)*
* Add ability to **search/find** songs
  * Hold **SHIFT** and press **S *(search)*** or **F *(find)*** *(only if KeyboardEnabled)*
</details>

<details>
  <summary><b>ScreenPlayerOptions</b> <i>(click to expand)</i></summary>

* Removed **D-Pad** Modifier since it breaks other Modifiers (like the new SpeedMod)
* Better and sorted **List of Options**
  * Including (next to) **all mods** from **OutFox/ITGmania/StepMania** *(depends on engine)*
  * If **SplitOptions** is enabled, everything will be **categorized**
* Shows **Player's MOD** & **BPM range** within **Name Badges**
  * Display **adjusts** according to the **current SpeedMod**
* Added various PlayerOptions:
  - **GameOptions:**
    - **FailType:** **Fail At 30 Misses** *originally ImmediateContinue but fails after 30 Misses*
    - **IIDXDifficultyGauge:**
      - **[Very Easy]** *Life begins ad 22%* & *Clear Threshold is 60%*
      - **[Easy & Normal]** *Life begins ad 22%* & *Clear Threshold is 80%*
      - **[Hard & Very Hard]** *Life begins ad 100%* & *Clear Threshold is 0%*
    - **IIDXDifficultyClass:**
      - **[Normal & Hard]** *Life begins ad 100%* & *Clear Threshold is 0%*
    - **LifeType:** **LifeLine** *(MGD|Battery)* & **Survival** *(Timer)*
    - **FlareLevel:** **Flare 1-10** & **Flare Float**
      - Ability to change between **Old** & **New** score requirement
      - Ability to have it **Accurate** *(uses SN2 scoring)*
    - **SongFrame:** Ability to change the SongFrame
      - Bunnies *(Pink Fuzzy Bunnies)*
      - Disconnect *(Disconnected Hardkore)*
      - Energy *(Energizer)*
      - Hasse *(Hasse Mich)*
      - Love *(Love Eternal)*
      - Nightmare *(Dream to Nightmare)*
      - Normal *(Default)*
      - Pandy *(Pandemonium)*
      - Smiley *(Summer ~Speedy Mix~)*
      - Vertex *(Base from VerTex)*
      - Virtual *(Virtual Emotion)*
    - **Judgment Fonts:** Ability to switch judgment fonts
      - ITG3
      - ITG3 Chroma
      - ITG2
      - ITG2 Chroma
      - ITG1
      - ITG1 Chroma
    - **Hold Judgment Fonts:** Ability to switch hold judgment fonts
      - ITG3
      - ITG3 Chroma
      - ITG2
      - ITG2 Chroma
  - **EngineOptions:**
    - **Fade:** Enable both **Fade In** & **F.I.Dynamic** to enable simulated **Dynamic Sudden**
      - Same goes for **Fade Out** & **F.O.Dynamic** for simulated **Dynamic Hidden**
  - **LuaOptions:**
    - **MovePlayerfieldStats:** Bring both **Combo & Judgment** either **nearer** towards or **farther** away from the **Receptors**
    - **ScoreTypes:** **Score**, **Percent**, **EX**, **SN2**, **A**, **IIDX**, **WIFE3***
      - Have the selected ScoreTypes **Additive** or **Subtractive**
      - Enable an additional FA+ Scoring to the selected ScoreType
      - WIFE3 *(from Etterna)* can't be selected if the GameMode is on **CountNotesSeperately** because of a judgment bug in the engine
    - **ErrorBar:** Selectable **Range of Judgment** to be displayed *(lowest first)*
    - **Column Cues:**
      - Shows either just where the **First Arrows/Notes** or **All Arrows/Notes** are *(only of there are no arrows/notes currently displayed)*
    - **Column Flashes:**
      - Selectable **Range of Judgment** to be displayed wen hit
    - **PlayerStats:** Selectable **Range of Judgment** to be displayed *(highest first)*
      - **IIDX** switches **StatsMode** to a fully functional **IIDX pacemaker** and shows **Player**, **Highscore** *(if available)* and **Target**
      - Ability to switch between **FullSize** & **MiniSize**
        - **Mini (Bottom/Top)** decides where the data is being displayed *(NoteGraph is being show on the opposite end)*
    - **PlayerNoteGraph:** Customizable **NoteGraph**
      - **Normal** *Steps per second*
      - **SPS** *Steps per second per Step*
      - **One** *Row of notes count as one*
      - **All** *Row counts all notes within*
      - **Fixed** *Display NoteGraph in a fixed rate: Red = 0-20 NPS | Black = 20-100 NPS*
      - **Adjusted** *Adjust NoteGraph to use the full height*
      - **ShowData** Shows **average & maximum NPS** next to **NoteGraph**
    - **Pacemaker:** Selectable **Grade** to reach during Gameplay
      - **±** sets the **Target** to a min-max-range of similar difficulties
        - Uses **StepCache** and **SPS** values to identify the song's actual difficulty
        - Uses **All Highscore Clears** over 50% of said difficulty
          - Falls back to 50% if no clears available to set range
    - **PacemakerOnFail:** What the game does when **Player fails the Pacemaker**
    - **PlayerAssists:** Ability to show **SpeedChanges/Stops** during Gameplay
    - **BeatBars:** *(ITGmania Only | since 0.8.0)*
      - Choose what to show: **Measure, Quarter, Eighth, Sixteenth**
    - **BeatBarsOutFox:** *(OutFox Only | since 4.11.0)*
      - Choose what to show: **Beats, Stops, BPMs**
    - **GreenNumber:**
      - Shows either **current** or also **min/max** amount of the song.
      - Show how many **ms** is needed for a note to approach the receptors.
        - Takes **current speed mod** into account
</details>

<details>
  <summary><b>ScreenGameplay</b> <i>(click to expand)</i></summary>

* Better **StatsDisplay** going from a range of 1-6 instead of just 3
  * Added option for a fully functional **IIDX pacemaker** with selectable target meter
  * Added **NoteGraph** *(red: 0-20 | black: 20-100)*
* Fixed **Rounds/Songs Display**
* Added back **Rotation** to **Judgments** & **Holds**
* Ability to change SpeedMod by 25/0.25
  * Disabled on OutFox-specific ones ***(Amod/CAmod/AVmod)***
* Shows **Current Speed & Mod**
* Added ability to restart current song
  * If **KeyboardEnabled**: Holding CTRL and press **R**
  * Else: Hold **EffectDown** and press **SELECT**
* Added ability to go to practice current song
  * If **KeyboardEnabled**: Holding CTRL and press **P**
  * Else: Hold **EffectUp** and press **SELECT**
</details>

<details>
  <summary><b>ScreenEvaluation</b> <i>(click to expand)</i></summary>

* Added **FlareRecord** *(if Flare used)*
* Re-added **marvelous/perfect/great color bar** on top of the **LifeGraph**
* Added more **Graphs** *(press left/right to switch graphs)*
  * **LifeGraph**
  * **JudgmentGraph** *Scatterplot*
  * **JudgmentGraph** *Histogram*
  * **JudgmentGraph** *over Time*
  * **TimingGraph** *over Time*
  * **PaceMaker** *Highscore* *(only if PlayerStats is in **IIDX** mode)*
  * **PaceMaker** *Target* *(only if PlayerStats is in **IIDX** mode)*
* Added ability to restart current song
  * If **KeyboardEnabled**: Holding CTRL and press **R**
  * Else: Hold **EffectDown** and press **SELECT**
* Added ability to go to practice current song
  * If **KeyboardEnabled**: Holding CTRL and press **P**
  * Else: Hold **EffectUp** and press **SELECT**
</details>

<details>
  <summary><b>StepCache</b> <i>(click to expand)</i></summary>

*(Caching additional info for each StepChart)*
  - Version *(StepCacheVersion during Caching)*
  - FirstRow *(For Preview)*
  - StepCounter *(Condensed StepCounter)*
  - StepsPerSecond *(Raw SPS)*
  - TrueFirstBeat *(Beat of First Real Note)*
  - TrueLastBeat *(Beat of Last Real Note)*
  - TrueBeats *(Real Duration of Stepchart in Beats)*
  - TrueMaxBPM *(Actual Highest BPM with Notes)*
  - TrueFirstSecond *(Second of First Real Note)*
  - TrueLastSecond *(Second of Last Real Note)*
  - TrueSeconds *(Real Duration of Stepchart in Seconds)*
  - GrooveStatsHash *(Needed for GrooveStats)*
  - chaosCount *(Etterna Only)*
  - maxVoltage *(Etterna Only)*
</details>

---

The following has been re-introduced from **OpenITG's ITG3Encore Theme**:
* **BPM Display** during GamePlay *(Disabled in Battle Mode & shows both players BPM if they are different from one another)*
* **Full Combo Splash Animation**
* **CustomMods** and **ScreenFilter**
* **Encore "Folders"**
* **OptionsList** *(Mostly functional)*
* **Fitness/Workout Mode** *(1 Player Only)*
* **USB Profile Stats**

Stuff might still need to get fixed, even if the fixed and re-introduced list/code are quite long/big.