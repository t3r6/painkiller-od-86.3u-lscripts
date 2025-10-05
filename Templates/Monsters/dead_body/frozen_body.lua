function frozen_body:OnInitTemplate()
	self:ReplaceFunction("Update", nil)
	self:ReplaceFunction("Tick", nil)
	self:ReplaceFunction("_Synchronize","Synchronize")
	self:ReplaceFunction("Synchronize")
end

function frozen_body:OnPrecache()
	Cache:PrecacheParticleFX("Snow_Giant_Walk")
end

function frozen_body:OnApply()
	MDL.SetRagdollLinearDamping(self._Entity,0.5)
	MDL.SetRagdollAngularDamping(self._Entity,0.5)
	self:EnableRagdoll(true)
	self._enabledRD = true
	self._died = true
	self._deathTimer = 99999
end

function frozen_body:OnCreateEntity()
	MDL.SetMaterial(self._Entity, "palskinned_freeze")
end

function frozen_body:OnDamage(damage, obj, type, x, y, z, nx, ny, nz, he,msg)
	if type ~= AttackTypes.Demon and x then
		self:AddPFX("Snow_Giant_Walk",0.3,Vector:New(x,y,z),Quaternion:New_FromNormal(nx,ny,nz))
	end
	return true
end

function frozen_body:RestoreFromSave()
	MDL.SetMaterial(self._Entity, "")
	MDL.SetMaterial(self._Entity, "palskinned_freeze")
end