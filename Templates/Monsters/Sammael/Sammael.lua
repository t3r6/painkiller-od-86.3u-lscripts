function o:OnInitTemplate()
	self:SetAIBrain()
	self._AIBrain._lastThrowTime = FRand(-4, -1)
	self._AIBrain._lastExplode = FRand(-4, -1)
end

function o:OnCreateEntity()
	self._nextexplode=1
	self:BindSound("actor/mw_sammael/sammael_wings",8,30,true)
	ENTITY.PO_EnableGravity(self._Entity,false)
	self._flyWithAngle = true
	self._retreatTag = nil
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
	self:BindSwordFlames()
	Game.MegaBossHealthMax = self.Health
	Game.MegaBossHealth = self.Health
	Hud.r_matBoss = Hud._matBossSamael
	local	l = self.s_SubClass.BillBoard
	if l then
		local obj = CloneTemplate(l.template)
		if l.offset then obj.Pos:Set(l.offset.X,l.offset.Y,l.offset.Z)
		else
		obj.Pos:Set(1.0,0.0,-0.1)
		end
		obj:Apply()
		ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
		self._bindedBill = obj
	end
	l = self.s_SubClass.Light
	if l then
		local obj = CloneTemplate(l.template)
		obj.Pos:Set(1.0,0.0,-0.1)
		obj:Apply()
		ENTITY.RegisterChild(self._Entity,obj._Entity,true,MDL.GetJointIndex(self._Entity, l.joint))
		self._bindedLight = obj
	end
end

function o:BindSwordFlames()
	self._swfl1 = self:BindFX("swflames1")
	self._swfl2 = self:BindFX("swflames2")
	self._swfl3 = self:BindFX("swflames3")
	self._swfl4 = self:BindFX("rootflame2")
end

function o:EndSwordFlames()
	PARTICLE.Die(self._swfl1)
	PARTICLE.Die(self._swfl2)
	PARTICLE.Die(self._swfl3)
	PARTICLE.Die(self._swfl4)
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type)
	if type == AttackTypes.Demon then
		return true
	end
	if he then
		local t,e,j = PHYSICS.GetHavokBodyInfo(he)
		local jName = MDL.GetJointName(e,j)
		if jName == "l_wing1" or jName == "r_wing1" or jName == "k_szyja" then
			self:PlaySoundHitBinded("hit")
			return false
		end
	else
		if type == AttackTypes.Physics then
			return true
		end
		if x and type == AttackTypes.Rocket then
			for ii,iv in self.vulnjoints do
				local x1,y1,z1 = self:GetJointPos(self.vulnjoints[ii])
				local dist = Dist3D(x,y,z,x1,y1,z1)
				Game:Print("odleglosc wybuchu od jointa : "..dist.." "..damage)
				if dist < 1.5 then
					damage = damage * (15/10 - dist)*10/15*self.Explosionmodifier
					self:PlaySoundHitBinded("hit")
					return false, damage
				end
			end
		end
	end
	return true
end

function o:CustomUpdate()
	if not self._died then
		local brain = self._AIBrain
		Game.MegaBossHealth = self.Health
	end
end

function o:CustomOnDeath()
	self.Immortal = true
	Game.MegaBossHealth = nil
	self._retreatTag = 0
	Game.MegaBossHealthMax = nil
	return true
end

function o:RestoreFromSave()
	CActor.RestoreFromSave(self)
	Hud.r_matBoss = Hud._matBossSamael
end

function o:OnThrow(aX, aY,aZ, angle, pitch)
	if math.random(100) < 50 then
		self.AiParams.throwAnim = "fireball"
		self.AiParams.throwRangeMin = 1
		self.AiParams.throwRangeMax = 300
		self.AiParams.ThrowableItem = "Sammael_Fireball.CItem"
		self.AiParams.throwDistMinus = 0
		self.AiParams.ThrowSpeed = 10
		self.AiParams.throwVelocity = 40
		self.AiParams.throwItemBindToOffset = Vector:New(0,0,0)
	else
		self.AiParams.throwAnim = "swarm"
		self.AiParams.throwRangeMin = 1
		self.AiParams.throwRangeMax = 400
		self.AiParams.ThrowableItem = "Sammael_Swarm.CActor"
		self.AiParams.throwItemBindToOffset = Vector:New(0,0,0)
	end
end

o.EnableRagdoll = empty
o.CreateGib = empty

o._CustomAiStates = {

FlyingIdle = {
	name = "FlyingIdle",
	active = false,
	flyPoints = {},
	once = false,
	lastPoint = nil,
	timer = 0,

	OnInit = function(self, brain)			-- dodac delay pomiedzy atakami
		self._notMoving = 0
	end;

	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		local aiParams = actor.AiParams

		if actor.Animation == "fly" and actor._isAnimating then
			return
		end

		if actor._flying then
			if brain._seeEnemy and brain._distToNearestEnemy < aiParams.throwRangeMax and brain._distToNearestEnemy > aiParams.throwRangeMin then
				if brain._lastThrow + aiParams.minDelayBetweenThrow < brain._currentTime then
					local angle = actor.angle
					local v = Vector:New(brain.r_closestEnemy._groundx - actor._groundx, 0, brain.r_closestEnemy._groundz - actor._groundz)
					v:Normalize()
					local angleToPlayer = math.atan2(v.X, v.Z)
					local aDist = AngDist(angle, angleToPlayer)
					if math.abs(aDist) < aiParams.throwMaxAngleYawDiff * 3.14/180 then
						actor:Stop()
						actor:RotateToVector(brain.r_closestEnemy._groundx,0,brain.r_closestEnemy._groundz)
						actor:SetAnim("fly",false)
						brain._lastThrow = brain._currentTime + FRand(0, 0.5)
						return
					end
				end
			end

			local zakres = actor._SphereSize * 0.6

			local rnd1 = FRand(-zakres, zakres)
			local rnd2 = FRand(-zakres, zakres)
			local rnd3 = FRand(-zakres, zakres)
			local v = Vector:New(0,0,0)
			local v2 = Vector:New(0,1,0)

			if self._lastPos then
				v2 = Vector:New(self._lastPos.X - actor.Pos.X,self._lastPos.Y - actor.Pos.Y,self._lastPos.Z - actor.Pos.Z)
				v = Vector:New(math.sin(actor._angleDest), 0, math.cos(actor._angleDest))
				v:Normalize()
				local zakres = actor._SphereSize * 0.6

			end
			self._lastPos = Clone(actor.Pos)
			self.timer = self.timer - 1
			if self.timer < 0 then
				if true then
					self.timer = aiParams.traceSpeed1

					ENTITY.RemoveRagdollFromIntersectionSolver(actor._Entity)
					local b,d,x,y,z,nx,ny,nz = WORLD.LineTrace(actor._groundx+rnd1,actor.Pos.Y+rnd2,actor._groundz+rnd3,
						actor._groundx+rnd1+v.X*3.0, actor.Pos.Y+rnd2+v.Y*3.0, actor._groundz+rnd3+v.Z*3.0)
					if d then
						local mul = FRand(2.0, 2.2)
						if math.random(100) < 50 then
							actor:FlyTo(x + nx*mul,y + ny*mul ,z + nz*mul, nil,nil,nil, 20)
						else
							actor:FlyForward(-mul*FRand(1,2), FRand(-30,30), FRand(-2,2),nil,true)
							return
						end
					end
				end
				if v2:Len() < 0.01 then
					self._notMoving = self._notMoving + 1
					if self._notMoving == 4 then
						actor:Stop()
					end
				else
					self._notMoving = 0
				end
				ENTITY.AddRagdollToIntersectionSolver(actor._Entity)
			end
		else

			self._notMoving = 0
			self.timer = -1

			if brain._distToNearestEnemy > 40 then
				local heig = 0
				if brain._distToNearestEnemy > 60 then
					actor._randomizedParams.FlySpeed = FRand(actor.FlySpeed * 2, actor.FlySpeed * 3)
				else
					actor._randomizedParams.FlySpeed = FRand(actor.FlySpeed * 1, actor.FlySpeed * 2)
				end
				actor:FlyTo(brain._enemyLastSeenPoint.X, brain._enemyLastSeenPoint.Y + heig, brain._enemyLastSeenPoint.Z, nil,nil,nil, 30)
				self.flyrandcnt = 0
			else

				actor._randomizedParams.FlySpeed = FRand(actor.FlySpeed * 0.9, actor.FlySpeed * 1.1)
				if brain._seeEnemy then
					actor:FlyTo(brain._enemyLastSeenPoint.X + FRand(-18,18), brain._enemyLastSeenPoint.Y + FRand(-1,5)+ aiParams.keepMinHeight, brain._enemyLastSeenPoint.Z + FRand(-18,18), nil,nil,nil, 30)
				else
					actor:FlyTo(brain._enemyLastSeenPoint.X + FRand(-8,8), brain._enemyLastSeenPoint.Y + FRand(-1,2)+ aiParams.keepMinHeight, brain._enemyLastSeenPoint.Z + FRand(-8,8), nil,nil,nil, 30)
				end

			end
		end
	end;


	Evaluate = function(self, brain)
		return 0.11
	end
},

SammaelThrow = {
	name = "SammaelThrow",
	active = false,

	OnInit = function(self, brain)
		local actor = brain._Objactor
		actor:Stop()
		if brain.r_closestEnemy then
			actor:RotateToVector(brain.r_closestEnemy._groundx, 0, brain.r_closestEnemy._groundz)
		end

		actor._disableHits = true
		self.active = true
		self.mode = 0
	end;

	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		local aiParams = actor.AiParams
		if self.mode == 0 then
			if not actor._isRotating then
				-- tu trace, czy nie trafi w sciane
				actor:SetAnim(aiParams.throwAnim, false)
				self.mode = 1
			end
		else
			if not actor._isAnimating or actor.Animation ~= aiParams.throwAnim then
				self.active = false
			end
		end
		brain._lastThrowTime = brain._currentTime
	end;

	OnRelease = function(self, brain)
		local actor = brain._Objactor
		local aiParams = actor.AiParams
		brain._lastThrowTime = brain._lastThrowTime + FRand(0,aiParams.minDelayBetweenThrow*0.5)
		self.active = false
		actor._disableHits = nil
	end;

	Evaluate = function(self, brain)
		if self.active then
			return 0.8
		else
			if brain.r_closestEnemy then
				local actor = brain._Objactor
				local aiParams = actor.AiParams
				if brain._lastThrowTime + aiParams.minDelayBetweenThrow < brain._currentTime then
					if actor._state ~= "ATTACKING" and brain._distToNearestEnemy < aiParams.throwRangeMax and brain._distToNearestEnemy > aiParams.throwRangeMin then
						return 0.61
					end
				end
			end
		end
		return 0
	end
},

Retreat = {
	name = "Retreat",
	active = false,

	OnInit = function(self, brain)
		local actor = brain._Objactor
		self.active=true
		local aiParams = actor.AiParams
		actor:SetAnim("summon",false)
	end;

	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		if actor._retreatTag == 0 then
			if actor.Animation ~= "summon" then
				local actorsElements = Actors.Elements
				local actorsCount = Actors.Count
				for i=1,actorsCount do
					local v = actorsElements[i]
					if v.Health > 0 and v.Model ~= "ghost" and v.Model ~= "sammael" then
						local obj = GObjects:Add(TempObjName(),CloneTemplate("Ghost_sammael.CActor"))
						obj.Pos.X = actor.Pos.X
						obj.Pos.Y = actor.Pos.Y
						obj.Pos.Z = actor.Pos.Z
						obj.angle = actor.angle
						obj._angleDest = actor._angleDest
						obj.Destpos.X = v.Pos.X
						obj.Destpos.Y = v.Pos.Y
						obj.Destpos.Z = v.Pos.Z
						obj:Apply()
						if obj.TimeToLive then
							obj.TimeToLive = FRand(obj.TimeToLive * 0.9, obj.TimeToLive * 1.1)
						end
						obj:Synchronize()
					end
				end
				MDL.SetMeshVisibility(actor._Entity,"soutaneSShape_add",true)
				MDL.SetMeshVisibility(actor._Entity,"polySurfaceShape16_add",true)
				MDL.SetMeshVisibility(actor._Entity,"r_polySurfaceShape4_add",true)
				MDL.SetMeshVisibility(actor._Entity,"r_polySurfaceShape5_add",true)
				MDL.SetMeshVisibility(actor._Entity,"r_polySurfaceShape6_add",true)
				MDL.SetMeshVisibility(actor._Entity,"l_polySurfaceShape4_add",true)
				MDL.SetMeshVisibility(actor._Entity,"l_polySurfaceShape5_add",true)
				MDL.SetMeshVisibility(actor._Entity,"l_polySurfaceShape6_add",true)
				MDL.SetMeshVisibility(actor._Entity,"polySurfaceShape21_add",true)
				MDL.SetMeshVisibility(actor._Entity,"polySurfaceShape23_add",true)
				MDL.SetMeshVisibility(actor._Entity,"polySurfaceShape31_add",true)
				MDL.SetMeshVisibility(actor._Entity,"polySurfaceShape25_add",true)
				actor._randomizedParams.FlySpeed = FRand(actor.FlySpeed * 2, actor.FlySpeed * 3)
				actor._retreatTag = 1
			end
		elseif actor._retreatTag == 1 then
			if math.abs(actor.retreatpoints[1].Y - actor.Pos.Y) < 1 then
				actor._retreatTag = 2
			elseif actor._state ~= "WALKING" then
				actor:FlyTo(actor.Pos.X,actor.retreatpoints[1].Y,actor.Pos.Z)
			end
			actor:RotateToVector(actor.retreatpoints[2].X,0,actor.retreatpoints[2].Z)
		elseif actor._retreatTag == 2 then
			if Dist3D(actor.retreatpoints[2].X,actor.retreatpoints[2].Y,actor.retreatpoints[2].Z,actor.Pos.X,actor.Pos.Y,actor.Pos.Z) < 1 then
				actor._retreatTag = 3
			else
				actor:FlyTo(actor.retreatpoints[2].X,actor.retreatpoints[2].Y,actor.retreatpoints[2].Z)
			end
		elseif actor._retreatTag == 3 then
			if Dist3D(actor.retreatpoints[3].X,actor.retreatpoints[3].Y,actor.retreatpoints[3].Z,actor.Pos.X,actor.Pos.Y,actor.Pos.Z) < 5 then
				self.active = false
				actor.Immortal = false
				GObjects:ToKill(actor)
			else
				actor:FlyTo(actor.retreatpoints[3].X,actor.retreatpoints[3].Y,actor.retreatpoints[3].Z)
			end
		end
	end;

	OnRelease = function(self, brain)
	end;

	Evaluate = function(self, brain)
		local actor = brain._Objactor
		if actor._retreatTag or self.active then
			return 0.9
		end
		return 0
	end
}

}