function o:OnCreateEntity()
	MDL.SetMeshVisibility(self._Entity, "sprayer_weapon_part3Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_weapon_part2Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_weapon_part1Shape", false)

	self._spart = self.s_SubClass.ParticlesDefinitions.flame
end

function o:CheckDamageFromFlame()
	local l = self.s_SubClass.ParticlesDefinitions.plaminek
	local v = Vector:New(math.sin(self.angle), 0, math.cos(self.angle))
	v:Normalize()
	local idx  = MDL.GetJointIndex(self._Entity,l.joint)
	local x2,y2,z2 = MDL.TransformPointByJoint(self._Entity, idx, 0.1,-0.5,0.0)
	local x3,y3,z3 = MDL.TransformPointByJoint(self._Entity, idx, 0.1+self.AiParams.attackRange,-0.5,0.0)
	local b,d,xcol,ycol,zcol,nx,ny,nz,he,e = WORLD.LineTrace(x2,y2,z2, x3+v.X,y2,z3+v.Z)

	if e then
		local obj = EntityToObject[e]
		if obj then
			if obj ~= self then
				if obj.OnDamage then
					if obj.Ignite then
						obj:Ignite(3)
					else
						obj:OnDamage(self.AiParams.weaponDamage, self, AttackTypes.Fire)
						if obj._Class == "CPlayer" then
							self._AIBrain._lastHitTime = self._AIBrain._currentTime
						end
					end
				end
			else
				Game:Print(self._Name.." flame col with self!!!!!!!!!!")
			end
		end
	end
end

function o:Lighter()
	if not self._lighterFX then
		local l = self.s_SubClass.ParticlesDefinitions.plaminek
		self._lighterFX = self:BindFX(l.pfx, l.scale, l.joint)
	end
end

function o:EndFlame()
	if self._flameFX then
		PARTICLE.Die(self._flameFX)
		self._flameFX = nil
	end
	if self._lighterFX then
		PARTICLE.Die(self._lighterFX)
		self._lighterFX = nil
	end
end

function o:CustomOnDeathAfterRagdoll()
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "weapon"), false)
end

function o:CustomOnGib()
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:weapon_part3Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:weapon_part2Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:weapon_part1Shape", false)
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "weapon"), false)
end