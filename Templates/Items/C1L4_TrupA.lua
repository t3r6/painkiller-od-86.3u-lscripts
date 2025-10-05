o.OnInitTemplate = CItem.StdOnInitTemplate

function C1L4_TrupA:OnCreateEntity()
    MDL.SetRagdollLinearDamping(self._Entity,0.99)
    MDL.SetRagdollAngularDamping(self._Entity,0.99)
    MDL.EnableRagdoll(self._Entity,true,ECollisionGroups.RagdollNonColliding)
end

function C1L4_TrupA:CustomOnDamage(damage,owner,attacktype,x,y,z,nx,ny,nz,he)
	if attacktype ~= AttackTypes.Demon then
		if he then
			local t,e,j = PHYSICS.GetHavokBodyInfo(he)
			if j < 21 then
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