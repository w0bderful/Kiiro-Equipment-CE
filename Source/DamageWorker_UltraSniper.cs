using RimWorld;
using Verse;

namespace KiiroEquipmentCE
{
    // Combat Extended replaces the projectile class, so the original Kiiro.SniperBullet
    // ("the higher the shooting level, the more likely it is to hit vital areas") never runs.
    // This keeps the same rule and the same chances as a damage worker.
    public class DamageWorker_UltraSniper : DamageWorker_AddInjury
    {
        private static readonly SimpleCurve ShootingToChance = new SimpleCurve
        {
            new CurvePoint(0f, 0f),
            new CurvePoint(5f, 0.1f),
            new CurvePoint(15f, 1f)
        };

        protected override BodyPartRecord ChooseHitPart(DamageInfo dinfo, Pawn pawn)
        {
            if (dinfo.IntendedTarget == pawn && dinfo.Instigator is Pawn shooter)
            {
                SkillRecord shooting = shooter.skills?.GetSkill(SkillDefOf.Shooting);
                if (shooting != null && Rand.Chance(ShootingToChance.Evaluate(shooting.Level)))
                {
                    foreach (BodyPartRecord part in pawn.health.hediffSet.GetNotMissingParts(tag: BodyPartTagDefOf.BloodPumpingSource))
                    {
                        return part;
                    }
                }
            }
            return base.ChooseHitPart(dinfo, pawn);
        }
    }
}
