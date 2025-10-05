o.OnInitTemplate = CItem.StdOnInitTemplate

function Hang_body:OnCreateEntity()
    MDL.SetRagdollLinearDamping(self._Entity,0.5)
    MDL.SetRagdollAngularDamping(self._Entity,0.5)
    MDL.EnableRagdoll(self._Entity,true,ECollisionGroups.RagdollNonColliding)
    MDL.SetRagdollHardDeactivator(self._Entity)
	local j = MDL.GetJointIndex(self._Entity, "chain_base_getmass")
    MDL.SetPinnedJoint(self._Entity, j, true)
end

function Hang_body:CustomOnDamage(damage,owner,attacktype,x,y,z,nx,ny,nz,he)
	if attacktype ~= AttackTypes.Demon then
		if he then
			local t,e,j = PHYSICS.GetHavokBodyInfo(he)
			if j > 2 then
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