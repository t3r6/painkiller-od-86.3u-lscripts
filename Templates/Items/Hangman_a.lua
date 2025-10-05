o.OnInitTemplate = CItem.StdOnInitTemplate

function Hangman_a:OnCreateEntity()
    MDL.SetRagdollLinearDamping(self._Entity,0.5)
    MDL.SetRagdollAngularDamping(self._Entity,0.5)
    MDL.EnableRagdoll(self._Entity,true,ECollisionGroups.RagdollNonColliding)
    MDL.SetRagdollHardDeactivator(self._Entity)
end

function Hangman_a:CustomOnDamage(damage,owner,attacktype,x,y,z,nx,ny,nz,he)
	if attacktype ~= AttackTypes.Demon then
		if he then
			local t,e,j = PHYSICS.GetHavokBodyInfo(he)
			if j > 4 then
				self.IsOrganic = true
				CActor:BloodFX(x,y,z,nx,ny,nz)
			else
				self.IsOrganic = false
			end
		end
	end
	return true
end

o.InDeathZone = CItem.StdInDeathZone