
function o:OnInitTemplate()
    self:SetAIBrain()
end

function o:OnCreateEntity()
	self.TimeToLive = 300 --10*30
	self:BindFX("peri",nil,"root")
	self._sndFly = self:BindRandomSound("flyLoop")
end

function o:CustomOnDamage(damage, obj, attacktype)
	if attacktype == AttackTypes.Suicide and obj == self then
		return true
	elseif attacktype == AttackTypes.Physics and not self._frozen then
		return true
	end
end

function o:CustomOnDeath()
	if not self._frozen then
		local x,y,z = ENTITY.GetPosition(self._Entity)
		self:PlaySound("gib",nil,nil,nil,nil,x,y,z)
		AddPFX('peri',0.2,Vector:New(self:GetJointPos("root")))
		AddPFX('Butcher_blood_small',1.5,Vector:New(self:GetJointPos("root")))
		GObjects:ToKill(self)
	else
		if self._sndFly then
			ENTITY.Release(self._sndFly)
			self._sndFly = nil
		end
	end
end

function o:CustomOnDeathDamage()
	return true
end

function o:CustomUpdate()
	if self.TimeToLive then
        self.TimeToLive = self.TimeToLive - 1
        if self.TimeToLive < 0 then
            self.TimeToLive = nil
            self.AIenabled = false
			self:ExplodeBarrel()
        end
    end
end

function o:CustomOnRagdollCollision(x,y,z,nx,ny,nz,j,velocity_me,velocity_other)
	if not self._gibbed then
		if velocity_me and velocity_other then
			if velocity_me + 2.0 > velocity_other then
				if self._frozen then
					self:PlaySound("gibFrozen",nil,nil,nil,nil,x,y,z)
				else
					self:PlaySound("gib",nil,nil,nil,nil,x,y,z)
				end
				local pos = Vector:New(x,y,z)
				local q = Quaternion:New_FromNormal(nx, ny, nz)

				self:BloodFX(x,y,z,nx,ny,nz)
				AddPFX(self.s_SubClass.gibFX,0.4,pos)
				AddPFX('Butcher_blood_small',1.5,pos,q)
				self._gibbed = true
				GObjects:ToKill(self)
			end
		end
	end
end

function o:ExplodeBarrel()
	if not self._exploded and not self_frozen then
        local x,y,z = self:GetJointPos("k_szyja")
		self._exploded = true

		local aiParams = self.AiParams
		WORLD.Explosion2(x,y,z, aiParams.Explosion.ExplosionStrength,aiParams.Explosion.ExplosionRange,self._Entity,AttackTypes.Suicide,aiParams.Explosion.Damage)
		-- sound
		self:PlaySound("onAttackOnce",20,150,nil,nil,x,y,z)

        self:AddPFX("explode")
		-- light
		AddAction({{"Light:a[1],a[2],a[3],200,200,100, 8, 10 , 1, 0.02,0.1,0.02"}},nil,nil,x,y,z)

        if self.Health > 0 then
			self:OnDamage(self.Health + 2, self)
		end
	end
end

function o:CustomOnFreeze()
	self.enableGibWhenHPBelow = nil
	if self.Health > 0 then
		self:OnDamage(self.Health + 2, self, AttackTypes.Physics)
	end
end