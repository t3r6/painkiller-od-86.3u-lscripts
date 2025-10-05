function o:OnInitTemplate()
    self:SetAIBrain()
    --self._AIBrain._lastSliceTime = 0
end

function o:OnPrecache()
	Cache:PrecacheParticleFX("BodyBlood")
	Cache:PrecacheParticleFX("Walking_Tree_greendymm")
	Cache:PrecacheParticleFX("Walking_Tree_greeneyes")
	Cache:PrecacheParticleFX("Walking_Tree_greenattack")
end

function o:OnCreateEntity()
	self._s1 = self:BindFX("smoke")
	self._p1 = self:BindFX("eye1")
	self._p2 = self:BindFX("eye2")
	self:BindSound("actor/mw_walking_tree/tree_loop",5,30,true)
end

function o:IfMissedPlaySound()
	local brain = self._AIBrain
	if brain then
		if brain._lastHitTime < brain._lastMissedTime then
			self:PlaySound("missed")
		end
	end
end

function o:RotateTo(ang,disableRotWithAnim)
	if self._state == "ATTACKING" or self._isWalking or disableRotWithAnim or not self:RotateToWithAnim(ang) then
		if not self._rotatingWithAnim then
			self._angleDest = math.mod(ang * math.pi/180, math.pi*2)
			self._isRotating = true
		end
	end
end

function o:Rotate(ang,disableRotWithAnim)
	if self._state == "ATTACKING" or self._isWalking or disableRotWithAnim or not self:RotateWithAnim(ang) then
		if not self._rotatingWithAnim then
			self._angleDest = math.mod(self.angle + ang * math.pi/180, math.pi*2)
			self._isRotating = true
		end
	end
end

function o:RotateToVector(tx,ty,tz,disableRotWithAnim)
    if self._state == "ATTACKING" or self._isWalking or disableRotWithAnim or not self:RotateToVectorWithAnim(tx,ty,tz) then
		if not self._rotatingWithAnim then
			self._angleDest = math.atan2(tx - self._groundx, tz - self._groundz)
			self._isRotating = true
		end
    end
end

------------------

function o:Ignite()
	if not self._burning then
		local p = Templates["PWalkingTreeBurningEffect.CProcess"]:New(self)
		p:Init()
		GObjects:Add(TempObjName(),p)
		self._burnProc = p
		self._AIBrain:RemoveState("FarAttack")
		self._AIBrain:AddState("attack")
		self.AiParams.attackRange = self.AiParams.attackRange / 2
	end
end

function o:CustomOnFreeze()
	if self._burnProc then
		self._AIBrain:RemoveState("attack")
		self._AIBrain:AddState("FarAttack")
		self.AiParams.attackRange = self.AiParams.attackRange * 2
	end
end

function o:Flame()
	if not self._flameFX then
		local s = self.s_SubClass.ParticlesDefinitions.atak
		
        local idx  = MDL.GetJointIndex(self._Entity,s.joint)
        local x2,y2,z2 = MDL.GetJointPos(self._Entity, idx)
        local q = Clone(Quaternion)
        q:FromEuler(0,-self.angle+math.pi/2,0)

	    self._flameFX = AddPFX(s.pfx, s.scale, Vector:New(x2,y2,z2), q)
	else
		Game:Print("flame started???") 
	end
end

function o:CheckDamageFromFlame()
	local angle = self.angle - 0.08
	local idx  = MDL.GetJointIndex(self._Entity,"root")
	local x2,y2,z2 = MDL.GetJointPos(self._Entity, idx)
	for gg=1,3 do
		local v = Vector:New(math.sin(angle), 0, math.cos(angle))
		angle = angle + 0.08
		v:Normalize()
		if gg == 2 then
			v:MulByFloat(self.AiParams.flameRange)
		else
			v:MulByFloat(self.AiParams.flameRange*0.9)
		end
		
		local b,d,xcol,ycol,zcol,nx,ny,nz,he,e = WORLD.LineTraceHitPlayerBalls(x2,y2,z2,x2+v.X,y2,z2+v.Z)
		if e then
			local obj = EntityToObject[e]
			if obj and obj.OnDamage then
				if obj ~= self then
					obj:OnDamage(self.AiParams.flameDamage*FRand(0.5,1.0), self)
					break
				end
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

function o:OnTick()
	if self._flameFX then
		local s = self.s_SubClass.ParticlesDefinitions.atak
	
		local idx  = MDL.GetJointIndex(self._Entity,s.joint)
		local x2,y2,z2 = MDL.GetJointPos(self._Entity,idx)
		
        local q = Clone(Quaternion)
        q:FromEuler(0,-self.angle+math.pi/2+FRand(-0.04,0.04),0)
		q:ToEntity(self._flameFX)
		ENTITY.SetPosition(self._flameFX,x2,y2,z2) 
	end
end

function o:CustomUpdate()
	if self._combustion > 0 then
		self._combustion = self._combustion - 1
	end
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type, nx, ny, nz)
	if not self._burning then
		if type == AttackTypes.Laser then
			self._combustion = self._combustion + 2
		elseif type == AttackTypes.Fire then
			self._combustion = self._combustion + 5
		end
		if self._combustion > 9 or type == AttackTypes.FlameThrower then
			self:Ignite()
		end
	end
	return false
end

function o:CustomOnDeath()
	self:EndFlame()
end

function o:CustomOnDeathDamage(he,x,y,z,obj, damage, type, nx, ny, nz)
	if not self._gibbed and not self._burning then
		if type == AttackTypes.Laser then
			self._combustion = self._combustion + 2
		elseif type == AttackTypes.Fire then
			self._combustion = self._combustion + 5
		end
		if self._combustion > 9 or type == AttackTypes.FlameThrower then
			self:Ignite()
		end
	end
	return false
end