const array<string> ids = {"deep-sea", "solar-eclipse", "koi-pond", "geode", "snow-globe", "blacklight", "porcelain", "paper-crane", "rocket-league", "poke-ball"};
const array<string> names = {"Deep Sea", "Solar Eclipse", "Koi Pond", "Geode", "Snow Globe", "Blacklight", "Porcelain", "Paper Crane", "Rocket League", "Poké Ball"};
const string prefix = "shotflix-ball-pack-2.";
string folder;
string equipped;
string savedBall;
string restoreBall;
string respawnSkin;
int countdownBall;
uint registered;
uint loaded;
double nextRegistration;
int mapNumber = -1;
int lastRunId = -1;
int lastRespawns;
int lastFalls;
bool recoveringSkin;
bool rebuildAfterCountdown;
bool hadBall;
double lastX, lastY, lastZ;
const double rollingSkinScale = .95;
void Main()
{
    folder = Plugins::Folder();
    savedBall = restoreBall = Storage::Get("equipped-ball", "");
    if (restoreBall == prefix + "reactor" || restoreBall == prefix + "clockwork")
    {
        savedBall = restoreBall = "";
        Storage::Set("equipped-ball", "");
    }
    MakePackInfo();
    MakeLeagueMenu();
    MakePokeMenu();
    nextRegistration = Host::Time() + .12;
}

void OnDisabled()
{
    ClearEffects();
}

void RegisterNext()
{
    if (registered == ids.length())
        return;

    string id = ids[registered];
    if (Cosmetics::AddBall(prefix + id, names[registered], "", folder + "previews/" + id + ".png",
                           IsVariant(prefix + id) ? folder + "models/home-" + id + ".txt" : SkinPath(id)))
        loaded++;
    else
    {
        if (restoreBall == prefix + id)
            restoreBall = "";
        Log::Warn("Could not load " + names[registered]);
    }

    registered++;
    if (registered == ids.length())
        Log::Info("Loaded " + loaded + "/" + ids.length() + " ShotFlix Pack 2 balls");
}

string RememberBall()
{
    string selected = Cosmetics::Equipped(Cosmetics::Ball);
    if (restoreBall != "")
    {
        if (selected == "" && registered == ids.length() && Cosmetics::Equip(Cosmetics::Ball, restoreBall))
            selected = restoreBall;
        if (selected == "")
            return selected;
        restoreBall = "";
    }

    string ownBall = selected.findFirst(prefix) == 0 ? selected : "";
    if (ownBall != savedBall)
    {
        savedBall = ownBall;
        Storage::Set("equipped-ball", ownBall);
    }
    return selected;
}

void ClearCountdownBall()
{
    if (countdownBall == 0)
        return;
    Draw::Remove(countdownBall);
    countdownBall = 0;
    Race::HideBall(false);
}

void ClearEffects()
{
    ClearCountdownBall();
    ClearInterior();
    ClearVariant();
}

void Update(float dt)
{
    UpdatePackInfo();
    if (registered < ids.length() && Host::Time() >= nextRegistration)
    {
        RegisterNext();
        nextRegistration = Host::Time() + .08;
    }
    bool restoringSkin = respawnSkin != "";
    if (restoringSkin)
    {
        if (Cosmetics::Equipped(Cosmetics::Ball) == "")
            Cosmetics::Equip(Cosmetics::Ball, respawnSkin);
        respawnSkin = "";
    }

    double x, y, z;
    bool hasBall = Race::BallPosition(x, y, z);
    string selected = RememberBall();
    UpdateLeagueMenu(selected);
    UpdatePokeMenu(selected);
    int currentMap = Host::MapNumber();
    int runId = Race::RunId();
    int respawns = Race::Respawns();
    int falls = Race::Falls();
    bool sameSkin = currentMap == mapNumber && selected == equipped && selected.findFirst(prefix) == 0;
    recoveringSkin = sameSkin && (recoveringSkin || falls > lastFalls);
    bool respawned = hasBall && currentMap == mapNumber &&
                     ((runId >= 0 && (!hadBall || runId != lastRunId)) || respawns != lastRespawns);
    rebuildAfterCountdown = sameSkin && (rebuildAfterCountdown || (recoveringSkin && respawned));
    lastRunId = runId;
    lastRespawns = respawns;
    lastFalls = falls;

    if (rebuildAfterCountdown && hasBall && Race::IsActive() && Cosmetics::Equip(Cosmetics::Ball, ""))
    {
        respawnSkin = selected;
        recoveringSkin = false;
        rebuildAfterCountdown = false;
    }

    double dx = x - lastX, dy = y - lastY, dz = z - lastZ;
    bool jumped = hasBall && hadBall && dx * dx + dy * dy + dz * dz > 560 * 560
                  && dt < .075;
    bool reset = currentMap != mapNumber || selected != equipped || hadBall != hasBall || jumped || respawned;
    if (reset)
        ClearEffects();
    // Re-equipping during the countdown restarts it. Show a separate model
    // until the host can rebuild the worn skin after the countdown.
    if (rebuildAfterCountdown && hasBall)
    {
        if (countdownBall == 0)
        {
            countdownBall = Draw::Model(SkinPath(selected.substr(prefix.length())));
            if (countdownBall != 0)
            {
                Draw::Scale(countdownBall, rollingSkinScale);
                Race::HideBall(true);
            }
        }
        if (countdownBall != 0)
            Draw::Move(countdownBall, x, y, z);
    }
    else if (!restoringSkin && respawnSkin == "")
        ClearCountdownBall();

    UpdateInterior(selected, hasBall, x, y, z, dt);
    UpdateVariant(selected, hasBall, x, y, z, reset ? 0 : dx, reset ? 0 : dy);
    equipped = selected;
    mapNumber = currentMap;
    hadBall = hasBall;
    lastX = x;
    lastY = y;
    lastZ = z;

}
