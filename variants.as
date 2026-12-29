int variantModel;

string variantPath;

double variantX, variantY, variantZ, variantW = 1;

const double variantDegrees = 57.295779513;



bool IsVariant(const string &in selected)

{

    return selected == prefix + "poke-ball" || selected == prefix + "rocket-league";

}



void ClearVariant()

{

    if (variantModel != 0) Draw::Remove(variantModel);

    variantModel = 0;

    variantPath = "";
    previewDragging = false;
    previewYaw = previewPitch = 0;

    variantX = variantY = variantZ = 0;

    variantW = 1;

}



void RollVariant(double dx, double dy)

{

    double distance = Math::sqrt(dx * dx + dy * dy);

    if (distance > .01)

    {

        double half = distance / 100;

        double sinHalf = Math::sin(half) / distance;

        double rx = -dy * sinHalf, ry = dx * sinHalf, rw = Math::cos(half);

        double x = rw * variantX + rx * variantW + ry * variantZ;

        double y = rw * variantY + ry * variantW - rx * variantZ;

        double z = rw * variantZ + rx * variantY - ry * variantX;

        double w = rw * variantW - rx * variantX - ry * variantY;

        double length = Math::sqrt(x*x + y*y + z*z + w*w);

        variantX = x / length;

        variantY = y / length;

        variantZ = z / length;

        variantW = w / length;

    }

    double pitch = 2 * (variantW * variantY - variantZ * variantX);

    double yaw = Math::atan2(2 * (variantW * variantZ + variantX * variantY), 1 - 2 * (variantY*variantY + variantZ*variantZ));

    double roll = Math::atan2(2 * (variantW * variantX + variantY * variantZ), 1 - 2 * (variantX*variantX + variantY*variantY));

    Draw::Turn(variantModel, -variantDegrees * Math::asin(pitch > 1 ? 1 : (pitch < -1 ? -1 : pitch)), yaw * variantDegrees, -roll * variantDegrees);

}



double previewYaw, previewPitch;
bool previewDragging;
float previousMouseX, previousMouseY;

void RotatePreview(double x, double y, double z, double radius, double facing)
{
    float mx, my;
    if (!Input::Down(Input::MouseLeft) || !Input::MousePosition(mx, my))
        previewDragging = false;
    else
    {
        if (previewDragging)
        {
            previewYaw += (mx - previousMouseX) * .65;
            previewPitch += (my - previousMouseY) * .65;
        }
        else
        {
            double ox, oy, oz, dx, dy, dz;
            if (Camera::Deproject(mx, my, ox, oy, oz, dx, dy, dz))
            {
                double cx = x - ox, cy = y - oy, cz = z - oz;
                double along = cx * dx + cy * dy + cz * dz;
                previewDragging = along > 0 && cx*cx + cy*cy + cz*cz - along*along <= radius*radius;
            }
        }
        previousMouseX = mx;
        previousMouseY = my;
    }
    Draw::Turn(variantModel, previewPitch, facing + previewYaw, 0);
}

void UpdateVariant(const string &in selected, bool hasBall, double x, double y, double z, double dx, double dy)

{

    if (!IsVariant(selected)) return;

    double px, py, pz, radius, facing;

    bool preview = Cosmetics::PreviewBall(px, py, pz, radius, facing);

    if (!preview && !hasBall)

    {

        ClearVariant();

        return;

    }

    string path = SkinPath(selected.substr(prefix.length()));

    if (path != variantPath)

    {

        int next = Draw::Model(path);

        if (next == 0) return;

        if (variantModel != 0) Draw::Remove(variantModel);

        variantModel = next;

        variantPath = path;

    }

    Draw::Scale(variantModel, preview ? radius / 50 : rollingSkinScale);

    Draw::Move(variantModel, preview ? px : x, preview ? py : y, preview ? pz : z);

    if (preview)

        RotatePreview(px, py, pz, radius, facing);

    else

        RollVariant(dx, dy);

}
