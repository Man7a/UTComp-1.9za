

class UTComp_LinkAltFire extends ZA_BalancedLinkAltFire;

function Projectile SpawnProjectile(Vector Start, Rotator Dir)
{
    local UTComp_PRI uPRI;

    if(weapon.owner.IsA('xPawn') && xPawn(Weapon.Owner).Controller!=None)
    {
        uPRI=class'UTComp_Util'.static.GetUTCompPRIFor(xPawn(Weapon.Owner).Controller);
        if(uPRI!=None)
            uPRI.NormalWepStatsPrim[9]+=2;
    }

    return Super.SpawnProjectile(Start, Dir);
}

defaultproperties
{

}
