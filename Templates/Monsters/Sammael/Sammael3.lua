function o:OnPrecache()
	Cache:PrecacheSounds({'actor/mw_guardian/guard_at2','actor/deto/deto-dynamite-explosion'})
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type)
	if type == AttackTypes.Demon then
		   return true
	end
	if not self._vulnerable  then
			self._hitmesh1 = true
			MDL.SetMeshVisibility(self._Entity,"soutaneSShape_add",true)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape16_add",true)
			MDL.SetMeshVisibility(self._Entity,"r_polySurfaceShape4_add",true)
			MDL.SetMeshVisibility(self._Entity,"r_polySurfaceShape5_add",true)
			MDL.SetMeshVisibility(self._Entity,"r_polySurfaceShape6_add",true)
			MDL.SetMeshVisibility(self._Entity,"l_polySurfaceShape4_add",true)
			MDL.SetMeshVisibility(self._Entity,"l_polySurfaceShape5_add",true)
			MDL.SetMeshVisibility(self._Entity,"l_polySurfaceShape6_add",true)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape21_add",true)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape23_add",true)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape31_add",true)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape25_add",true)
			self._hitmeshtime = self._AIBrain._currentTime
		return true
	else
		if he then
			local t,e,j = PHYSICS.GetHavokBodyInfo(he)
			local jName = MDL.GetJointName(e,j)
			if jName == "l_wing1" or jName == "r_wing1" or jName == "k_szyja" then
				if damage > self.Health then
					self._toexplode={}
					self._toexplodetime={}
					self._nextexplode=1
					Game.MegaBossHealth = nil
					Game.MegaBossHealthMax = nil
					Hud.r_matBoss = Hud._matBossFace
				else
					self:PlaySoundHitBinded("hit")
				end
				return false
			end
		end
	end
	return true
end

function o:OnThrow(aX, aY,aZ, angle, pitch)
	if math.random(100) < 50 then
		self.AiParams.throwAnim = "fireball"
		self.AiParams.throwRangeMin = 1
		self.AiParams.throwRangeMax = 300
		self.AiParams.ThrowableItem = "Sammael_Fireball2.CItem"
		self.AiParams.throwDistMinus = 0
		self.AiParams.ThrowSpeed = 10
		self.AiParams.throwVelocity = 40
		self.AiParams.throwItemBindToOffset = Vector:New(0,0,0)
	else
		self.AiParams.throwAnim = "swarm"
		self.AiParams.throwRangeMin = 1
		self.AiParams.throwRangeMax = 400
		self.AiParams.ThrowableItem = "Sammael_Swarm2.CActor"
		self.AiParams.throwItemBindToOffset = Vector:New(0,0,0)
	end
end

function o:CustomUpdate()
	if not self._died then
		local brain = self._AIBrain
		Game.MegaBossHealth = self.Health
	end
	if self._hitmesh1 then
		if self._hitmeshtime + self.hitmeshdelay < self._AIBrain._currentTime then
			self._hitmesh1 = nil
			MDL.SetMeshVisibility(self._Entity,"soutaneSShape_add",false)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape16_add",false)
			MDL.SetMeshVisibility(self._Entity,"r_polySurfaceShape4_add",false)
			MDL.SetMeshVisibility(self._Entity,"r_polySurfaceShape5_add",false)
			MDL.SetMeshVisibility(self._Entity,"r_polySurfaceShape6_add",false)
			MDL.SetMeshVisibility(self._Entity,"l_polySurfaceShape4_add",false)
			MDL.SetMeshVisibility(self._Entity,"l_polySurfaceShape5_add",false)
			MDL.SetMeshVisibility(self._Entity,"l_polySurfaceShape6_add",false)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape21_add",false)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape23_add",false)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape31_add",false)
			MDL.SetMeshVisibility(self._Entity,"polySurfaceShape25_add",false)
		end
	end
	if self._vulnerable then
		for i,v in self._toexplodetime do
			if v < self._AIBrain._currentTime then
				self._toexplodetime[i] = nil
				WORLD.Explosion2(self._toexplode[i].X,self._toexplode[i].Y,self._toexplode[i].Z, self.groundexpstr,self.groundexpran,nil,AttackTypes.Rocket,self.groundexpdam)
				SOUND.Play3D("actor/deto/deto-dynamite-explosion",self._toexplode[i].X,self._toexplode[i].Y,self._toexplode[i].Z,22,48)
			    AddPFX(self.Exploparticle,self.Exploparticlescale, self._toexplode[i])
				self._toexplode[i]=nil
			end
		end
		if self._AIBrain._lastExplode + self._earthexplodetime < self._AIBrain._currentTime then
			--check if some are waiting to be exploded
			if table.getn(self._toexplodetime) < 1 then
				self._vulnerable = false
				self:BindSwordFlames()
				self._toexplode={}
				self._toexplodetime={}
				self._nextexplode=1
			end
		else
 			local ax,ay,az = ENTITY.GetPosition(Player._Entity)
			local rnd = self.hitgroundscatter
			while math.random(100) < self.exphits do
				local a = ax + FRand(-rnd, rnd)
				local b = az + FRand(-rnd, rnd)
				local zn,idx = WPT.GetClosest(a,ay,b)
				if idx > -1 then
					local xx,xy,xz = WPT.GetPosition(zn,idx)
					AddPFX(self.hitgroundFX,self.hitgroundFXscale,Vector:New(xx,xy,xz))
					SOUND.Play3D("actor/mw_guardian/guard_at2",xx,xy,xz,22,40)
					self._toexplode[self._nextexplode] = Vector:New(xx,xy,xz)
					self._toexplodetime[self._nextexplode] = self._AIBrain._currentTime + self._singleexpdelay
					self._nextexplode=self._nextexplode+1
				end
			end
		end
	end
end

function o:CustomOnDeath()
	Game.MegaBossHealth = nil
	Game.MegaBossHealthMax = nil
	local monsters = GObjects:GetAllObjectsByClass("CActor")
	for i,v in monsters do
		if v.BaseObj == self.AiParams.spawn then
			v.s_SubClass.SoundsDefinitions.death = nil
			v:OnDamage(v.Health+1)
		end
	end
	if self.s_SubClass.SoundsDefinitions.death and not self._disableDeathSounds then
		self:BindRandomSound("death",nil,nil,self:GetAnyJoint())
	end
	local brain = self._AIBrain
	local aiParams = self.AiParams
	for i,v in aiParams.aiGoals do
		brain:RemoveState(v)
	end
	aiParams.aiGoals = {"die"}
	brain:AddState("die")
	self._disableDeathSounds = true
	self._disableHits = true
	self._dying = true
	self.Health = 0
	return true
end

function o:BindSwordFlames()
	self._swfl1=self:BindFX("Bswflames1")
	self._swfl2=self:BindFX("Bswflames2")
	self._swfl3=self:BindFX("Bswflames3")
	self._swfl4=self:BindFX("rootflame")
end

o._CustomAiStates.Explodeearth = {
	name = "Explodeearth",
	active = false,
    timer = 0,

	OnInit = function(self, brain)
		local actor = brain._Objactor
		brain._lastExplode = brain._currentTime
		actor:SetAnim("firerain",false)
		self.active=true
	end;

	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		if actor.Animation ~= "firerain" then
			actor._vulnerable =  true
			actor:EndSwordFlames()
			self.active= false
		end
	end;

	OnRelease = function(self, brain)
	end;

	Evaluate = function(self, brain)
		local actor = brain._Objactor
		if self.active or brain._lastExplode + actor._explodedelay + actor._earthexplodetime < brain._currentTime then
			return 0.8
		end
		return 0.1
	end
}

o._CustomAiStates.Retreat = nil
o._CustomAiStates.Comeback = {
	name = "Comeback",
	active = false,
	state = 0,

	OnInit = function(self, brain)
		local actor = brain._Objactor
		self.active = true
		self.state = 1
	end;

	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		actor._randomizedParams.FlySpeed = FRand(actor.FlySpeed * 2, actor.FlySpeed * 3)
		if self.state == 1 then
			if Dist3D(actor.comebackpoints[3].X,actor.comebackpoints[3].Y,actor.comebackpoints[3].Z,actor.Pos.X,actor.Pos.Y,actor.Pos.Z) < 5 then
				self.state=2
			else
				actor:FlyTo(actor.comebackpoints[3].X,actor.comebackpoints[3].Y,actor.comebackpoints[3].Z)
			end
		elseif self.state == 2 then
			if Dist3D(actor.comebackpoints[2].X,actor.comebackpoints[2].Y,actor.comebackpoints[2].Z,actor.Pos.X,actor.Pos.Y,actor.Pos.Z) < 1 then
				self.state=3
			else
				actor:FlyTo(actor.comebackpoints[2].X,actor.comebackpoints[2].Y,actor.comebackpoints[2].Z)
			end
		elseif self.state == 3 then
			if Dist3D(actor.comebackpoints[1].X,actor.comebackpoints[1].Y,actor.comebackpoints[1].Z,actor.Pos.X,actor.Pos.Y,actor.Pos.Z) < 5 then
				self.active=false
				actor.Comebacktag=false
			else
				actor:FlyTo(actor.comebackpoints[1].X,actor.comebackpoints[1].Y,actor.comebackpoints[1].Z)
			end
		end
	end;

	OnRelease = function(self, brain)
	end;

	Evaluate = function(self, brain)
		local actor = brain._Objactor
		if actor.Comebacktag or self.active then
			return 0.9
		end
		return 0.01
	end
}