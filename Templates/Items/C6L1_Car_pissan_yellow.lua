
function o:CustomOnGib()
	local x,y,z = MDL.GetJointPos(self._Entity,0)
	if self.Explosion then
		local e = self.Explosion
		WORLD.Explosion2(x,y,z, e.stren, e.range, nil, AttackTypes.Rocket, e.damage)
		AddPFX(e.fx,e.fxSize,Vector:New(x,y,z))
		self:PlaySound("explosion",nil,nil,nil,nil,x,y,z)

		Game._EarthQuakeProc:Add(x,y,z, e.eqTimeOut, e.eqRange, e.eqCamera, e.eqCamera, 1.0)
	end
	MDL.SetRagdollCollisionGroup(self._Entity, ECollisionGroups.RagdollColliding)

--	MDL.SetRagdollLinearDamping(self._Entity,0.1)
	MDL.SetRagdollAngularDamping(self._Entity,0.8)

	self._fxb = self:BindFX("burnin")
	self:AddTimer("endfire",FRand(4.0,5.0))
end