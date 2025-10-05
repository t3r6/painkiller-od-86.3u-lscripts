o.OnInitTemplate = CActor.StdOnInitTemplate

function Biomechanoid:OnPrecache()
	Cache:PrecacheParticleFX(self.flamerFX)
	Cache:PrecacheParticleFX(self.flame_FX)
	Cache:PrecacheSounds({"actor/deaths/biomechanoid", "actor/deaths/biomechanoid2", "actor/deaths/biomechanoid3", "actor/deaths/biomechanoid4"})
end

function Biomechanoid:OnCreateEntity()
	l = self.s_SubClass.BillBoard
	if l then
		local obj = CloneTemplate(l.template)
		obj.Pos:Set(0,-0.4,0)
		obj:Apply()
		ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
		self._bindedBill = obj
		local obj = CloneTemplate(l.template)
		obj.Pos:Set(0,0.4,0)
		obj:Apply()
		ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
		self._bindedBill2 = obj
	end
	self:BindFX('ambient1')
	self:BindFX('ambient3')
	self._Flame2=self:BindFX('ambient2')
	self:BindRandomSound("idle")
	self:BindRandomSound("electricity")
end

function Biomechanoid:Flame()
	if not self._flameFX then
		local idx  = MDL.GetJointIndex(self._Entity,"l_finger")
		local x2,y2,z2 = MDL.GetJointPos(self._Entity, idx)
		local x3,y3,z3 = MDL.TransformPointByJoint(self._Entity, idx, 1,0,0)
		local v2 = Vector:New(x3 - x2, y3 - y2, z3 - z2)
		v2:Normalize()
		local q = Clone(Quaternion)
		q:FromNormalX(v2.X, v2.Y, v2.Z)
		self._flameFX = AddPFX(self.flamerFX, 0.4, Vector:New(x2,y2,z2),q )
		if self._flameProc then
			Game.freezeUpdate = true
			if debugMarek then Game:Print("self._flameProc juz istnieje") end
		end
		self._flameProc = true
		SOUND3D.Play(self._soundSample)
		SOUND3D.SetVolume(self._soundSample, 100.0, 0.3)
		SOUND3D.SetPosition(self._soundSample,self._groundx,self._groundy,self._groundz)
		if self._Flame2 then
			PARTICLE.Die(self._Flame2)
			self._Flame2 = nil
		end
	end
end

function Biomechanoid:FlameEnd()
	if self._flameFX then
		PARTICLE.Die(self._flameFX)
		self._flameFX = nil
	end

	self._flameProc = nil

	if not self._Flame2 and self.flame_FX then
		self._Flame2 = self:BindFX(self.flame_FX,0.1,"l_finger",0,0,0.2)
	end
end

function Biomechanoid:CustomOnDamage(he,x,y,z,obj, damage, type)
	if he then
        local t,e,j = PHYSICS.GetHavokBodyInfo(he)
        local jName = MDL.GetJointName(e,j)
		local s = self.s_SubClass
		if s.notBleedingJoints[jName] then
			if not self._hitDelay then
				self._hitDelay = 1
			end
			return false, damage/2
		end
	elseif type == AttackTypes.Physics then
		return true
	end
	return false
end

function Biomechanoid:CheckDamageFromFlame()
	local idx  = MDL.GetJointIndex(self._Entity,"l_finger")
	local x2,y2,z2 = MDL.TransformPointByJoint(self._Entity, idx, 1,0,1)
	local x3,y3,z3 = MDL.TransformPointByJoint(self._Entity, idx, 1+self.AiParams.attackRange2,0,1)
	local b,d,xcol,ycol,zcol,nx,ny,nz,he,e = WORLD.LineTraceHitPlayerBalls(x3,y3,z3, x2,y2,z2)
	if e then
		local obj = EntityToObject[e]
		if obj then
			if obj ~= self then
				if obj.Ignite then
					obj:Ignite(3)
				else
					if obj.OnDamage then
						--if debugMarek then Game:Print("flame col with "..obj._Name) end
						obj:OnDamage(self.flameDamage, self)
						Game:Print("loc "..obj._Class)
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

function Biomechanoid:CustomUpdate()
	if self.flame_FX and self._flameFX and self.Animation ~= "attack3" then
		self:FlameEnd()
		SOUND3D.SetVolume(self._soundSample, 0.0)
		SOUND3D.Stop(self._soundSample)
	end
end

function Biomechanoid:OnTick()
	if self._flameFX and self._flameProc then
		local idx  = MDL.GetJointIndex(self._Entity,"l_finger")
		--Game:Print("PBindPFXToJoint:itck "..idx)
		local x2,y2,z2 = MDL.GetJointPos(self._Entity, idx)
		local x3,y3,z3 = MDL.TransformPointByJoint(self._Entity, idx, 1,0,0)
		local v2 = Vector:New(x3 - x2, y3 - y2, z3 - z2)
		v2:Normalize()

		local q = Clone(Quaternion)
		q:FromNormalX(v2.X, v2.Y, v2.Z)
		q:ToEntity(self._flameFX)
		ENTITY.SetPosition(self._flameFX,x2,y2,z2)
	end
end

function Biomechanoid:CustomOnDeath()
	if self._flameFX then
		PARTICLE.Die(self._flameFX)
		self._flameFX = nil
	end
	if self._Flame2 then
		PARTICLE.Die(self._Flame2)
		self._Flame2 = nil
	end
	if self._bindedBill then
		GObjects:ToKill(self._bindedBill)
		self._bindedBill = nil
		GObjects:ToKill(self._bindedBill2)
		self._bindedBill2 = nil
	end
end