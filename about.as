[Setting name="Ball description"
description="Shows the labeled lineup and ball descriptions."]
bool openPackFromSettings = false;

const string ballDescriptions =
    "Deep Sea has a glowing anglerfish lure.\n"
    "Solar Eclipse has a moving ring of fire.\n"
    "Koi Pond has two koi swimming in blue water.\n"
    "Geode pulses with pink and purple crystals.\n"
    "Snow Globe has a village under falling snow.\n"
    "Blacklight glows with neon streaks.\n"
    "Porcelain pairs blue dragons with gold cracks.\n"
    "Paper Crane spreads its wings in flight.\n"
    "Rocket League lights come in white, green or orange.\n"
    "Poké Ball has five designs. Use the dropdown\n"
    "in Customize for either of the last two balls.";

UI::Window@ settingsLineup;

void MakePackInfo()
{
    @settingsLineup = UI::CreateWindow();
    settingsLineup.SetAnchor(.70f, .635f);
    settingsLineup.SetPivot(.5f, .5f);
    settingsLineup.SetBlocksClicks(false);
    settingsLineup.SetPadding(12, 10);
    settingsLineup.SetRowGap(7);
    settingsLineup.SetBackground(.014f, .018f, .025f, .97f);
    settingsLineup.SetCornerRadius(12);
    settingsLineup.zOrder = 900;
    settingsLineup.visible = false;
    settingsLineup.AddImage(folder + "lineup-settings.png", 390, 164);
    settingsLineup.NewRow();
    UI::Text@ settingsDetails = settingsLineup.AddText(ballDescriptions, 15);
    settingsDetails.SetColor(1, 1, 1, 1);
    settingsDetails.SetWidth(390);
    settingsLineup.NewRow();
    UI::Text@ settingsNote = settingsLineup.AddText(
        "The Home Screen uses placeholder models.\n"
        "Full effects play in Customize and in-game.\n"
        "Replays and PB ghosts use your\n"
        "selected Public skin.", 14);
    settingsNote.SetColor(1, 1, 1, 1);
    settingsNote.SetWidth(390);
}

void UpdatePackInfo()
{
    bool inManager = Plugins::ManagerShown();
    settingsLineup.visible = inManager && openPackFromSettings;
    if (!inManager && openPackFromSettings)
    {
        openPackFromSettings = false;
        Storage::Set("setting.openPackFromSettings", "false");
    }
}

UI::Window@ leagueWindow;
UI::Dropdown@ leagueColors;
const array<string> leagueSuffix = {"", "-green", "-orange"};
int leagueColor;

string SkinPath(const string &in id)
{
    if (id == "poke-ball") return folder + "models/" + id + pokeSuffix[pokeChoice] + ".txt";
    return folder + "models/" + id + (id == "rocket-league" ? leagueSuffix[leagueColor] : "") + ".txt";
}

void MakeLeagueMenu()
{
    string saved = Storage::Get("league-light", "");
    int index = leagueSuffix.find(saved);
    leagueColor = index < 0 ? 0 : index;
    @leagueWindow = UI::CreateWindow();
    leagueWindow.SetAnchor(.74f, .32f);
    leagueWindow.SetPivot(0, 0);
    leagueWindow.SetBlocksClicks(true);
    leagueWindow.SetBackground(.026f, .034f, .051f, .92f);
    leagueWindow.AddText("Rocket League lights", 18);
    leagueWindow.NewRow();
    @leagueColors = leagueWindow.AddDropdown(208);
    leagueColors.AddOption("White");
    leagueColors.AddOption("Green");
    leagueColors.AddOption("Orange");
    leagueColors.selected = leagueColor;
    leagueWindow.visible = false;
}

void UpdateLeagueMenu(const string &in selected)
{
    double x, y, z, radius, facing;
    leagueWindow.visible = selected == prefix + "rocket-league" &&
                           Cosmetics::PreviewBall(x, y, z, radius, facing);
    if (!leagueWindow.visible || !leagueColors.Changed()) return;
    int choice = leagueColors.selected;
    if (choice == leagueColor || choice < 0 || choice >= int(leagueSuffix.length())) return;
    int previous = leagueColor;
    leagueColor = choice;
    Cosmetics::RemoveBall(selected);
    if (!Cosmetics::AddBall(selected, "Rocket League", "", folder + "previews/rocket-league.png", SkinPath("rocket-league")))
    {
        leagueColor = previous;
        leagueColors.selected = previous;
        Cosmetics::AddBall(selected, "Rocket League", "", folder + "previews/rocket-league.png", SkinPath("rocket-league"));
    }
    else Storage::Set("league-light", leagueSuffix[leagueColor]);
    Cosmetics::Equip(Cosmetics::Ball, selected);
}

UI::Window@ pokeWindow;
UI::Dropdown@ pokeMenu;
const array<string> pokeSuffix = {"", "-great", "-ultra", "-master", "-premier"};
int pokeChoice;

void MakePokeMenu()
{
    int saved = pokeSuffix.find(Storage::Get("poke-design", ""));
    pokeChoice = saved < 0 ? 0 : saved;
    @pokeWindow = UI::CreateWindow();
    pokeWindow.SetAnchor(.74f, .32f);
    pokeWindow.SetPivot(0, 0);
    pokeWindow.SetBlocksClicks(true);
    pokeWindow.SetBackground(.026f, .034f, .051f, .92f);
    pokeWindow.AddText("Poké Ball design", 18);
    pokeWindow.NewRow();
    @pokeMenu = pokeWindow.AddDropdown(208);
    pokeMenu.AddOption("Poké Ball");
    pokeMenu.AddOption("Great Ball");
    pokeMenu.AddOption("Ultra Ball");
    pokeMenu.AddOption("Master Ball");
    pokeMenu.AddOption("Premier Ball");
    pokeMenu.selected = pokeChoice;
    pokeWindow.visible = false;
}

void UpdatePokeMenu(const string &in selected)
{
    double x, y, z, radius, facing;
    pokeWindow.visible = selected == prefix + "poke-ball" &&
                         Cosmetics::PreviewBall(x, y, z, radius, facing);
    if (!pokeWindow.visible || !pokeMenu.Changed()) return;
    int choice = pokeMenu.selected;
    if (choice == pokeChoice || choice < 0 || choice >= int(pokeSuffix.length())) return;
    int previous = pokeChoice;
    pokeChoice = choice;
    Cosmetics::RemoveBall(selected);
    if (!Cosmetics::AddBall(selected, "Poké Ball", "", folder + "previews/poke-ball.png", SkinPath("poke-ball")))
    {
        pokeChoice = previous;
        pokeMenu.selected = previous;
        Cosmetics::AddBall(selected, "Poké Ball", "", folder + "previews/poke-ball.png", SkinPath("poke-ball"));
    }
    else Storage::Set("poke-design", pokeSuffix[pokeChoice]);
    Cosmetics::Equip(Cosmetics::Ball, selected);
}
