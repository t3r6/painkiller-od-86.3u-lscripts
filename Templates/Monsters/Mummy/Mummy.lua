function Mummy:OnInitTemplate()
	self:SetAIBrain()
	self._AIBrain._lastThrowTime = FRand(-5, 1)
end

function Mummy:OnPrecache()
	Cache:PrecacheParticleFX("torch_hitground")
	Cache:PrecacheParticleFX("Mummy_flame")
end

function Mummy:OnCreateEntity()
	self:BindSound("actor/mw_mummy/mummy_loop",1,15,true)
	if self.flame_FX then
		self:Flame2()
	end

	local l = self.s_SubClass.Light
	if l then
		if Game._numberOfDynLigths < 3 then
			Game._numberOfDynLigths = Game._numberOfDynLigths + 1
			local obj = CloneTemplate(l.template)
			obj.Pos:Set(0,0,0.6)
			obj:Apply()
			ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
			self._bindedLight = obj
		end
	end
	l = self.s_SubClass.BillBoard
	if l then
		local obj = CloneTemplate(l.template)
		obj.Pos:Set(0,0,0.6)
		obj:Apply()
		ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
		self._bindedBill = obj
	end
end

function Mummy:Flame2()
	if not self._Flame2 then
		self._Flame2 = self:BindFX(self.flame_FX,0.22,"weapon",0,0,0.6)	--1.05,-0.6,0.0)
	end
end

function Mummy:CheckDamageFromFlame()
	local angle = self.angle - 0.08

	local range = {self.AiParams.flameRange * 0.9, self.AiParams.flameRange * 0.9, self.AiParams.flameRange}
	for gg=1,3 do
		local v = Vector:New(math.sin(angle), 0, math.cos(angle))
		angle = angle + 0.08
		v:Normalize()
		v:MulByFloat(range[gg])

		local s = self.s_SubClass.ParticlesDefinitions.atak

		local idx  = MDL.GetJointIndex(self._Entity,s.joint)
		local x2,y2,z2 = MDL.GetJointPos(self._Entity, idx)
		y2 = y2 - 0.2
		local b,d,xcol,ycol,zcol,nx,ny,nz,he,e = WORLD.LineTraceHitPlayerBalls(x2,y2,z2, x2+v.X,y2,z2+v.Z)
		if e then
			--Game:Print("flame col")
			local obj = EntityToObject[e]
			if obj and obj.OnDamage and obj._Class ~= "CItem" then
				if obj ~= self then
					obj:OnDamage(self.AiParams.flameDamage*FRand(0.5,1.0), self)
					break
				end
			end
		end
	end
end

function Mummy:Flame()
	if not self._flameFX then
		local s = self.s_SubClass.ParticlesDefinitions.atak
		local aiParams = self.AiParams

	    self._flameFX = self:BindFX(s.pfx, s.scale, s.joint, aiParams.weaponBindPosShift.X, aiParams.weaponBindPosShift.Y, aiParams.weaponBindPosShift.Z, true, aiParams.weaponBindRot.X, aiParams.weaponBindRot.Y, aiParams.weaponBindRot.Z)
	else
		if debugMarek then Game:Print("flame started???") end
	end
end

function Mummy:EndFlame()
	Game:Print("flame end")
	if self._flameFX then
		PARTICLE.Die(self._flameFX)
		self._flameFX = nil
	end
end

function Mummy:CustomDelete()
	self:EndFlame()
	Game._numberOfDynLigths = Game._numberOfDynLigths - 1
end

function o:BloodFX(x,y,z,nx,ny,nz)
	if nx then
		self:AddPFX("but",0.1,Vector:New(x,y,z),Quaternion:New_FromNormal(nx,ny,nz))
		return
	end
	self:AddPFX("but",0.3,Vector:New(x,y,z))
end

function Mummy:CustomOnDeath()
	self:EndFlame()
	self:Flame2()
	self:StopSoundGrouped("scream")
end

function Mummy:CustomOnRagdollCollision(x,y,z,nx,ny,nz,j)
	if j == 21 then			-- gaszenie pochodni
		if self._bindedLight then
			--ENTITY.UnregisterAllChildren(self._Entity)		-- dodac typ
			GObjects:ToKill(self._bindedLight)
			self._bindedLight = nil
			local q = Quaternion:New_FromNormal(nx,ny,nz)
			AddPFX("torch_hitground", 0.2, Vector:New(x,y,z),q)
		end
		if self._bindedBill then
			--ENTITY.UnregisterAllChildren(self._Entity)
			GObjects:ToKill(self._bindedBill)
			self._bindedBill = nil
		end
		if self._Flame2 then
			PARTICLE.Die(self._Flame2)
			self._Flame2 = nil
		end
	end
end

function Mummy:OnTick()
	if self._bindedLight then
		local l = Templates[self.s_SubClass.Light.template]
		local rnd = FRand(0.85, 1.0)
		local i = l.Intensity
		LIGHT.SetIntensity(self._bindedLight._Entity, i * rnd)
		local f = l.StartFalloff * rnd
		local radius = l.Range * rnd
		LIGHT.SetFalloff(self._bindedLight._Entity,f,radius)
	end
end
