function o:OnInitTemplate()
    self:SetAIBrain()
    self._AIBrain._lastThrowTime = FRand(-4, -1)
	self._AIBrain._lastFireDamage = {}
    if IsGermanBuild() then
		self.DeathTimer = 4
	end
end

function o:OnCreateEntity()
	self:BindSound("actor/mw_guardian/guard_loop",10,50,true)
end

function o:OnStartAnim()
	self:endfire()
end

function o:Shakeg()
	Game._EarthQuakeProc:Add(self.Pos.X,self.Pos.Y,self.Pos.Z, 20, 8, 0.1, 0.1, false)
end

function o:CustomOnDeath()
	self:endfire()
end

function o:CustomUpdate()
	if self._burning then
		local aiParams = self.AiParams
		for i,obj in Game.Players do
			if Dist3D(self._groundx, self._groundy, self._groundz, obj._groundx, obj._groundy, obj._groundz) < aiParams.fireRange then
				if not self._AIBrain._lastFireDamage[obj] or self._AIBrain._lastFireDamage[obj] < self._AIBrain._currentTime then
					obj:OnDamage(aiParams.weaponDamage, self, AttackTypes.Fire)
					self._AIBrain._lastFireDamage[obj] = self._AIBrain._currentTime + 0.2
				end
			end
		end
	end
end

function o:startfire()
	if not self._burning then
		self._burning = true
		self.seljointflame1 = self:BindFX("magma_attack",0.8,"r_forearm")
		self.seljointflame2 = self:BindFX("magma_attack",0.8,"l_forearm")
		self.seljointflame3 = self:BindFX("magma_attack",0.8,"k_szyja")
		self.seljointflame4 = self:BindFX("magma_attack",0.8,"spine1")
	end
end

function o:endfire()
	if self._burning then
		self._burning = nil
		PARTICLE.Die(self.seljointflame1)
		self.seljointflame1=nil
		PARTICLE.Die(self.seljointflame2)
		self.seljointflame2=nil
		PARTICLE.Die(self.seljointflame3)
		self.seljointflame3=nil
		PARTICLE.Die(self.seljointflame4)
		self.seljointflame4=nil
	end
end