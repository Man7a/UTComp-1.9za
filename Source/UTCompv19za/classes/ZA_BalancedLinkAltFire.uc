class ZA_BalancedLinkAltFire extends LinkAltFire;

function Projectile SpawnProjectile(vector Start, rotator Dir)
{
    local LinkProjectile Proj;
    local MutUTComp M;

    foreach Weapon.DynamicActors(class'MutUTComp', M)
        break;
    if (M == None || !M.bUseAirborneBalance)
        return Super.SpawnProjectile(Start, Dir);

    Start += Vector(Dir) * 10.0 * LinkGun(Weapon).Links;
    Proj = Weapon.Spawn(class'UTComp_LinkProjectile',,, Start, Dir);
    if (Proj != None)
    {
        Proj.Links = LinkGun(Weapon).Links;
        Proj.LinkAdjust();
    }
    return Proj;
}
