
function Hang_body_frozen:OnCreateEntity()
    MDL.SetRagdollLinearDamping(self._Entity,0.5)
    MDL.SetRagdollAngularDamping(self._Entity,0.5)
    MDL.EnableRagdoll(self._Entity,true,ECollisionGroups.RagdollNonColliding)
    MDL.SetRagdollHardDeactivator(self._Entity)
    MDL.SetMaterial(self._Entity, "palskinned_freeze")
	local j = MDL.GetJointIndex(self._Entity, "chain_base_getmass")
    MDL.SetPinnedJoint(self._Entity, j, true)
end

function Hang_body_frozen:CustomOnDamage(damage,owner,attacktype,x,y,z,nx,ny,nz,he)
	if attacktype ~= AttackTypes.Demon then
		if he then
			local t,e,j = PHYSICS.GetHavokBodyInfo(he)
			if j > 2 then
				self.IsOrganic = true
				self:AddPFX("Snow_Giant_Walk",0.3,Vector:New(x,y,z),Quaternion:New_FromNormal(nx,ny,nz))
			else
				self.IsOrganic = false
			end
		end
	end
	return true
end

function Hang_body_frozen:RestoreFromSave()
	MDL.SetMaterial(self._Entity, "")
	MDL.SetMaterial(self._Entity, "palskinned_freeze")
end

o.InDeathZone = CItem.StdInDeathZone