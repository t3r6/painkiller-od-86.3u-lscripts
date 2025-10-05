function o:OnInitTemplate()
	self:SetAIBrain()
end

function o:OnCreateEntity()
	MDL.SetMeshVisibility(self._Entity, "sprayer_weapon_part3Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_weapon_part2Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_weapon_part1Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_zapalovacShape", false)

	local weapons = {o.s_SubClass.ParticlesDefinitions.sprejflame1, o.s_SubClass.ParticlesDefinitions.sprejflame2, o.s_SubClass.ParticlesDefinitions.sprejflame3}

	self._spart = weapons[math.random(3)]
end

function o:Flame()
	if not self._flameFX then
		local s=self._spart
		local aiParams = self.AiParams

		self._flameFX = self:BindFX(s.pfx, s.scale, s.joint, aiParams.weaponBindPosShift.X, aiParams.weaponBindPosShift.Y, aiParams.weaponBindPosShift.Z, true, aiParams.weaponBindRot.X, aiParams.weaponBindRot.Y, aiParams.weaponBindRot.Z)
	else
		if debugMarek then Game:Print("flame started???") end
	end
end

function o:CheckDamageFromFlame()
	local s = self._spart
	local idx  = MDL.GetJointIndex(self._Entity,s.joint)
	local x2,y2,z2 = MDL.TransformPointByJoint(self._Entity, idx, 0.0,0.0,0.5)
	local x3,y3,z3 = MDL.TransformPointByJoint(self._Entity, idx, -0.2,0.05,0.5)

	local v = Vector:New(x3 - x2, 0, z3 - z2)
	v:Normalize()
	v:MulByFloat(self.AiParams.attackRange)

	local b,d,xcol,ycol,zcol,nx,ny,nz,he,e = WORLD.LineTrace(x3,y2,z3, x3+v.X,y2,z3+v.Z)

	if e then
		local obj = EntityToObject[e]
		if obj then
			if obj ~= self then
				if obj.OnDamage and obj._Class ~= "CItem" then
					obj:OnDamage(self.AiParams.weaponDamage, self)
					if obj._Class == "CPlayer" then
						self._AIBrain._lastHitTime = self._AIBrain._currentTime
					end
				end
			else
				Game:Print(self._Name.." flame col with self!!!!!!!!!!")
			end
		end
	end
end

function o:EndFlame()
	if self._flameFX then
		PARTICLE.Die(self._flameFX)
		self._flameFX = nil
	end
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type)
	if he then
		local t,e,j = PHYSICS.GetHavokBodyInfo(he)
		local jName = MDL.GetJointName(e,j)
		if self.s_SubClass.notBleedingJoints[jName] then
			return true
		end
	end
end

function o:CustomOnDeath()
	self:EndFlame()
	self:StopSoundGrouped("spraying")
end

function o:CustomOnDeathAfterRagdoll()
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "zapalovac1"), false)
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "weapon"), false)
end

function o:CustomOnGib()
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:weapon_part3Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:weapon_part2Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:weapon_part1Shape", false)
	MDL.SetMeshVisibility(self._Entity, "sprayer_uv_03:zapalovacShape", false)
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "zapalovac1"), false)
	MDL.EnableJoint(self._Entity, MDL.GetJointIndex(self._Entity, "weapon"), false)
end