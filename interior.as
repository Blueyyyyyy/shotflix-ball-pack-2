int interior;
int craneWings;
bool wingsOpen;
array<int> flurries(8);
double snowTime, snowWind, snowSpeed;
int secondKoi;
int pond;
double tiltX, tiltY, velocityX, velocityY;
int lantern;
double flash;

void ClearInterior()
{
    if (interior != 0) Draw::Remove(interior);
    if (craneWings != 0) Draw::Remove(craneWings);
    craneWings = 0;
    wingsOpen = false;
    if (lantern != 0) Draw::Remove(lantern);
    if (secondKoi != 0) Draw::Remove(secondKoi);
    secondKoi = 0;
    if (pond != 0) Draw::Remove(pond);
    pond = 0;
    tiltX = tiltY = velocityX = velocityY = 0;
    for (uint i = 0; i < flurries.length(); ++i)
    {
        if (flurries[i] != 0) Draw::Remove(flurries[i]);
        flurries[i] = 0;
    }
    snowTime = snowWind = snowSpeed = 0;
    interior = lantern = 0;
    flash = 0;
}

void UpdateInterior(const string &in selected, bool hasBall, double x, double y, double z, float dt)
{
    bool koi = selected == prefix + "koi-pond";
    if (!koi && selected != prefix + "paper-crane" && selected != prefix + "snow-globe" && selected != prefix + "deep-sea") return;
    double px, py, pz, radius, facing;
    bool preview = Cosmetics::PreviewBall(px, py, pz, radius, facing);
    if (!preview && !hasBall)
    {
        ClearInterior();
        return;
    }
    double scale = preview ? radius / 50 : rollingSkinScale;
    if (preview)
    {
        x = px;
        y = py;
        z = pz;
    }
    if (selected == prefix + "paper-crane")
    {
        UpdateCrane(x, y, z, scale, preview, facing);
        return;
    }
    if (selected == prefix + "snow-globe")
    {
        UpdateVillage(x, y, z, scale, preview, facing, dt);
        return;
    }
    if (koi)
    {
        if (interior == 0) interior = Draw::Model(folder + "models/koi-fish.txt");
        if (secondKoi == 0) secondKoi = Draw::Model(folder + "models/koi-fish.txt");
        if (pond == 0) pond = Draw::Model(folder + "models/pond.txt");
        if (pond != 0)
        {
            double vx, vy, vz;
            if (!preview && Race::BallVelocity(vx, vy, vz))
            {
                tiltX += (vx - velocityX) * .025;
                tiltY += (vy - velocityY) * .025;
                velocityX = vx;
                velocityY = vy;
            }
            double damping = 1.0 / (1.0 + 3.0 * dt);
            tiltX *= damping;
            tiltY *= damping;
            double amplitude = Math::sqrt(tiltX * tiltX + tiltY * tiltY);
            if (amplitude > 12)
            {
                tiltX *= 12 / amplitude;
                tiltY *= 12 / amplitude;
            }
            Draw::Scale(pond, scale);
            Draw::Move(pond, x, y, z);
            Draw::Turn(pond, tiltX + .6 * Math::sin(Host::Time() * 2), 0, -tiltY);
        }
        SwimKoi(interior, x, y, z, scale, 0);
        SwimKoi(secondKoi, x, y, z, scale, 3.14159265);
        return;
    }
    if (interior == 0)
        interior = Draw::Model(folder + "models/angler.txt");
    if (lantern == 0)
        lantern = Draw::Model(folder + "models/lantern.txt");
    if (interior == 0 || lantern == 0) return;

    double strength, hx, hy, hz, nx, ny, nz;
    bool ground;
    while (Race::NextBounce(strength, hx, hy, hz, nx, ny, nz, ground))
        if (ground && !preview) flash = 1;
    flash -= dt * 3.5;
    if (flash < 0) flash = 0;
    double yaw = preview ? facing : 0;
    double angle = yaw * 0.01745329252;
    Draw::Scale(interior, scale);
    Draw::Turn(interior, 0, yaw, 0);
    Draw::Move(interior, x, y, z);
    // The antenna model is centered on its root, with the pearl in the same mesh space.
    double sway = 3.2 * Math::sin(Host::Time() * 2.62) + 1.4 * flash;
    Draw::Scale(lantern, scale);
    Draw::Turn(lantern, 0, yaw, sway);
    Draw::Move(lantern, x + scale * .17706 * Math::cos(angle) + scale * 6.201064 * Math::sin(angle),
               y + scale * .17706 * Math::sin(angle) - scale * 6.201064 * Math::cos(angle), z + scale * 6.769697);
}

void SwimKoi(int fish, double x, double y, double z, double scale, double phase)
{
    if (fish == 0) return;
    double t = -Host::Time() * .72 + phase;
    double wave = Math::sin(t * 6);
    double depth = 9 * Math::cos(t) + 2 * Math::sin(t * 2 + phase) - 6;
    Draw::Scale(fish, scale);
    Draw::Move(fish, x + 17 * scale * Math::cos(t), y + 21 * scale * Math::sin(t), z + scale * depth);
    Draw::Turn(fish, -32 * Math::sin(t), Math::atan2(17 * Math::sin(t), 21 * Math::cos(t)) * 57.2957795 + 5 * wave, 6 * Math::sin(t * 2));
}

void UpdateVillage(double x, double y, double z, double scale, bool preview, double facing, float dt)
{
    if (interior == 0) interior = Draw::Model(folder + "models/village.txt");
    if (interior != 0)
    {
        Draw::Scale(interior, scale);
        Draw::Move(interior, x, y, z);
        Draw::Turn(interior, 0, preview ? facing + 90 : 90, 0);
    }
    double vx, vy, vz;
    double speed = 0;
    if (!preview && Race::BallVelocity(vx, vy, vz))
        speed = Math::sqrt(vx*vx + vy*vy);
    double target = speed > 500 ? 1 : speed / 500;
    snowSpeed += (target - snowSpeed) * dt * 3 / (1 + dt * 3);
    snowWind += dt * (.26 + 2.6 * snowSpeed);
    snowTime += dt * (5 + 9 * snowSpeed);
    for (uint i = 0; i < flurries.length(); ++i)
    {
        if (flurries[i] == 0)
            flurries[i] = Draw::Model(folder + "models/flurry" + i + ".txt");
        int id = flurries[i];
        if (id == 0) continue;
        double fall = snowTime + i * 6.25;
        double height = 32 - (fall - Math::floor(fall / 49) * 49);
        double angle = snowWind + i * 2.4;
        Draw::Move(id, x + scale * 3 * Math::sin(angle), y + scale * 3 * Math::cos(angle), z + scale * height);
        Draw::Scale(id, scale);
        Draw::Turn(id, 0, angle * 57.2957795, 0);
    }
}

void UpdateCrane(double x, double y, double z, double scale, bool preview, double facing)
{
    if (interior == 0) interior = Draw::Model(folder + "models/origami.txt");
    if (craneWings == 0)
    {
        craneWings = Draw::Model(folder + "models/origami-wings.txt");
        if (craneWings != 0) Draw::Show(craneWings, false);
    }
    if (interior == 0 || craneWings == 0) return;
    double yaw = preview ? facing : 0;
    Draw::Scale(interior, scale);
    Draw::Move(interior, x, y, z);
    Draw::Turn(interior, 0, yaw, 0);
    double fraction;
    bool flying = !preview && Race::IsActive() &&
                  Camera::Sweep(x, y, z, x, y, z - 3, 49.5, fraction) && fraction >= 1;
    if (flying != wingsOpen)
    {
        wingsOpen = flying;
        Draw::Show(craneWings, flying);
        Log::Info(flying ? "Crane wings open" : "Crane wings folded");
    }
    if (flying)
    {
        Draw::Scale(craneWings, scale);
        Draw::Move(craneWings, x, y, z);
        Draw::Turn(craneWings, 0, yaw, 0);
    }
}
