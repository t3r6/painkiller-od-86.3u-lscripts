function o:OnPrecache()
	Cache:PrecacheSounds({"actor/deaths/bloody_surgeon_off", "actor/deaths/blood1", "actor/falls/fall3", "actor/falls/fall8", "actor/falls/fall9", "actor/zombie_soldier/zombs_bodyfalls1", "actor/zombie/zombie-weapon-lost3", "actor/zombie/zombie-weapon-lost2"})
end

function o:OnInitTemplate()
    self:StdOnInitTemplate()
	self._AIBrain._lastThrowTime = FRand(-5, 1)
end

function o:OnApply()
	self._bsound1=self:BindRandomSound("surgeon_loop1")
	self._bsound2=self:BindRandomSound("surgeon_loop2")
end

function o:CustomOnDamage(he,x,y,z,obj,damage, type,nx,ny,nz)
    if type == AttackTypes.Demon or self._frozen then
        return false
    end

    if he then
        local t,e,j = PHYSICS.GetHavokBodyInfo(he)
        local jName = MDL.GetJointName(e,j)
		local s = self.s_SubClass
		if s.notBleedingJoints[jName] then
			if HasShieldFX[type] then
				self:PlaySound("deflect",nil,nil,nil,nil,x,y,z)
			end
			local s = s.ParticlesDefinitions.hitSaw
			local q
			if nz then
				q = Quaternion:New_FromNormal(-nx,-ny,-nz)
			end
			AddPFX(s.pfx,s.scale,Vector:New(x,y,z),q)
			return true
		end
	end
	return false
end

o.CustomOnDeathDamage = o.CustomOnDamage

function o:CustomOnDeathAfterRagdoll()
	self:StopBinds()
end

function o:Throw()
	if self._AIBrain and self._AIBrain._enemyLastSeenTime > 0 then
		local aiParams = self.AiParams
		local obj = GObjects:Add(TempObjName(),CloneTemplate(aiParams.ThrowableItem))
		self.Joint = MDL.GetJointIndex(self._Entity, aiParams.throwItemBindTo)
	    local x,y,z = MDL.TransformPointByJoint(self._Entity,self.Joint,aiParams.holdJointDisplace.X,aiParams.holdJointDisplace.Y, aiParams.holdJointDisplace.Z)

		obj.ObjOwner = self
		obj.Pos.X = x
		obj.Pos.Y = y
		obj.Pos.Z = z

		local v = Vector:New(Player._groundx - x, (Player._groundy + 1.7) - y, Player._groundz - z)
		v:Normalize()

		local angleToPlayer = math.atan2(v.X, v.Z)

		local aDist = AngDist(self.angle, angleToPlayer)
		if math.abs(aDist) > 30 * math.pi/180 then
			--Game:Print("z orienacji")
			v = Vector:New(math.sin(self.angle), 0, math.cos(self.angle))
			v:Normalize()
		end

		local force = aiParams.ThrowSpeed * FRand(0.8, 1.2)
        v:MulByFloat(force)

		obj.Rot:FromEuler( 0, -self.angle, 0)
		obj._RotAngle = self.angle

		obj:Apply()
		obj:Synchronize()
		obj._enabled = true
		ENTITY.SetVelocity(obj._Entity, v.X, v.Y, v.Z)
		MDL.SetMeshVisibility(self._Entity,"R_discShape", false)
	end
end

function o:StartSplats()
	if not self._flameFX then
	local s = self.s_SubClass.ParticlesDefinitions.splat
		if s then
			local idx  = MDL.GetJointIndex(self._Entity,s.joint)
		    local x2,y2,z2 = MDL.GetJointPos(self._Entity, idx)
	        local q = Clone(Quaternion)
		    q:FromEuler(0,-self.angle+math.pi/2,0)
		    self._flameFX = AddPFX(s.pfx, s.scale, Vector:New(x2,y2,z2), q)
		end
	end
end

function o:BExplode()
	self:BindFX('explode')
end

function o:StopSplats()
	if self._flameFX then
		PARTICLE.Die(self._flameFX)
		self._flameFX = nil
	end
end

function o:ShowDisk()
	MDL.SetMeshVisibility(self._Entity,"R_discShape", true)
end

function o:StopBinds()
	if self._bsound1 then
		local snd = SND.GetSound3DPtr(self._bsound1)
		if snd then
			SOUND3D.SetVolume(snd, 100)
			SOUND3D.SetVolume(snd, 0, 1.0)
		else
			ENTITY.Release(self._bsound1)
		end
		self._bsound1 = nil
	end

	if self._bsound2 then
		local snd = SND.GetSound3DPtr(self._bsound2)
		if snd then
			SOUND3D.SetVolume(snd, 100)
			SOUND3D.SetVolume(snd, 0, 1.0)
		else
			ENTITY.Release(self._bsound2)
		end
		self._bsound2 = nil
	end
end

