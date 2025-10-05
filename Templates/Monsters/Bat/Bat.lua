function o:OnInitTemplate()
	self:StdOnInitTemplate()
	self._AIBrain._batfly = false
	self._AIBrain._landAfterAttack = false
end

function o:OnCreateEntity()
	ENTITY.PO_EnableGravity(self._Entity, false)
	self._flyWithAngle = true
end

function o:CustomOnFreeze()
	if not self._died then
		self._disableDeathSounds = true
		self:PO_Create()
		self._SphereSize = ENTITY.PO_GetMaxSphereRay(self._Entity)
		ENTITY.EnableDeathZoneTest(self._Entity,true)
		if self.Health > 0 then
			self:OnDamage(self.Health + 2, self, AttackTypes.Physics)
		end
	end
end

function o:OnDeathUpdate()
	if not self._enabledRD then
		self:EnableRagdoll(true)
		ENTITY.PO_EnableGravity(self._Entity, true)
	else
		if self._deathTimer > 0 then
			self._deathTimer = self._deathTimer - 1
		else
			GObjects:ToKill(self)
		end
	end
end

function o:CustomOnRagdollCollision(x,y,z,nx,ny,nz,j,velocity_me,velocity_other)
	if not self._gibbed and self._frozen then
		if velocity_me and velocity_other then
			if velocity_me > velocity_other + 5.0 then
				if self._frozen then
					self:PlaySound("gibFrozen",nil,nil,nil,nil,x,y,z)
				else
					self:PlaySound("gib",nil,nil,nil,nil,x,y,z)
				end
				local pos = Vector:New(x,y,z)
				local q = Quaternion:New_FromNormal(nx, ny, nz)

				self:BloodFX(x,y,z,nx,ny,nz)
				AddPFX(self.deathparticle,0.4,pos)
				self._gibbed = true
				GObjects:ToKill(self)
			end
		end
	end
end

function o:RestoreFromSave()
	CActor.RestoreFromSave(self)
	if self._activated then
		self.CustomUpdate = self.ActivationUpdate
	end
end

function o:ActivationUpdate()
	self._activated = self._activated - 1/30
	if self._activated < 0 then
		self._activated = nil
		self.CustomUpdate = nil
		GObjects:ToKill(self)
	end
end

--------------------------
o._CustomAiStates = {

BatHear = {
	name = "BatHear",
	active = false,

	OnInit = function(self, brain)
		self.lastTimeHEAR = brain._currentTime
		brain._landAfterAttack = false
	end;

	OnUpdate = function(self, brain)
		if self.lastTimeHEAR + 0.7 < brain._currentTime and table.getn(ActiveSounds) > 0 then
			local actor = brain._Objactor
			local aiParams = actor.AiParams
			local soundOfHiPrio = nil
			--if debugMarek then Game:Print(actor._Name.." Sound det : "..ActiveSounds[1][1]) end
			for i,v in ActiveSounds do
				--if i ~= "__mode" then
					local dist = Dist3D(v[4], v[5], v[6], actor._groundx, actor._groundy, actor._groundz)
					dist = dist / aiParams.hearing
					if dist < v[8] then
						local inRange = 1
						if dist > v[7] then
							local d = dist - v[7]
							d = d/(v[8] - v[7])
							if math.random(100) < d*100 then
								inRange = 0
							end
						end
						if inRange == 1 then
							if soundOfHiPrio then
								if soundOfHiPrio[2] < v[2] then
									soundOfHiPrio = v
								end
							else
								soundOfHiPrio = v
							end
						end
					end
				--end
			end
			if soundOfHiPrio then
				self.lastTimeFIRE = brain._currentTime
				--if debugMarek then Game:Print("Sound heard : "..soundOfHiPrio[1]) end
				actor:Stop()
				brain._batfly = true
				brain._batflySndSrc = Vector:New(soundOfHiPrio[4], soundOfHiPrio[5], soundOfHiPrio[6])
				--if not actor.DEBUG_SND then
				--	actor.DEBUG_SND = {}
				--end
				--table.insert(actor.DEBUG_SND, {brain._batflySndSrc.X, brain._batflySndSrc.Y, brain._batflySndSrc.Z})
			end
		end
	end;

	Evaluate = function(self, brain)
		return 0.02
	end
},

--------------------------
BatEscape = {
	name = "BatEscape",
	active = false,

	OnInit = function(self, brain)
		local actor = brain._Objactor

		local v = Vector:New(brain._batflySndSrc.Z - actor.Pos.Z, 0, actor.Pos.X - brain._batflySndSrc.X)
		v:Normalize()
		local displace = FRand(2.5,6)		-- left/right
		if math.random(100) < 50 then
			displace = -displace
		end
		local d = displace * FRand(0.5,1.0)
		local dxx = actor.Pos.X + v.X * d
		local dzz = actor.Pos.Z + v.Z * d

		local b,d2 = WORLD.LineTraceFixedGeom(dxx, actor.Pos.Y, dzz,	 dxx, actor.Pos.Y - d, dzz)
		if b then
			--Game:Print("nie mogl w dol!!")
			d = FRand(0, d2 * 0.33)
		end

		local dyy = actor.Pos.Y - math.abs(d)

	--	DEBUG1 = actor.Pos.X DEBUG2 = actor.Pos.Y DEBUG3 = actor.Pos.Z
	--	DEBUG4 = dxx DEBUG5 = dyy DEBUG6 = dzz

		actor:PlaySound("wings")
		PlayLogicSound("ANIMAL",actor.Pos.X, actor.Pos.Y, actor.Pos.Z,2,3,actor)

		actor:FlyTo(dxx, dyy, dzz, false)

		self._lastPosX = actor.Pos.X
		self._lastPosY = actor.Pos.Y
		self._lastPosZ = actor.Pos.Z
		self._fin = false
		self._up = 0
		self._timeOut = 30 * 60 * 2				-- po 2 minutach latania ginie
		self.checkTime = 0.99

		actor._activated = actor.AiParams.dieAfterActivationTime
		actor.CustomUpdate = actor.ActivationUpdate
	end;

	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		local aiParams = actor.AiParams

		self._timeOut = self._timeOut - 1
		if self._timeOut < 0 then				-- narazie
			actor:OnDamage(actor.Health + 2, actor)
			return
		end

		if not actor._isWalking then
			if self._fin then
				actor:SetIdle()
				ENTITY.SetVelocity(actor._Entity,0,0,0)
				brain._batfly = false
			else
				--Game:Print("fly next")
				actor:FlyForward(FRand(4,8), math.random(-20,20), FRand(self._up, self._up+2))
				self._up = self._up + 1
				if self._up > 8 then
					self._up = 8
				end
			end
		else
			self.checkTime = self.checkTime + aiParams.collisionCheckSpeed
			if (self.checkTime > 1) and not self._fin then		--if (math.random(100) < aiParams.collisionCheckSpeed) and not self._fin then
				self.checkTime = self.checkTime - 1
				local v = Vector:New(self._lastPosX - actor.Pos.X, self._lastPosY - actor.Pos.Y, self._lastPosZ - actor.Pos.Z)
				--Game:Print("mag="..v.X*v.X+v.Y*v.Y+v.Z*v.Z)
				v:Normalize()
				local distCheck = 2.2
				 --DEBUG1 = actor.Pos.X DEBUG2 = actor.Pos.Y DEBUG3 = actor.Pos.Z
				 --DEBUG4 = actor.Pos.X-v.X*distCheck DEBUG5 = actor.Pos.Y-v.Y*distCheck DEBUG6 = actor.Pos.Z-v.Z*distCheck

				if self._up > 0 then
					local b,d,x,y,z,nx,ny,nz,he,e = WORLD.LineTraceFixedGeom(actor.Pos.X,actor.Pos.Y,actor.Pos.Z, actor.Pos.X,actor.Pos.Y + distCheck,actor.Pos.Z)
					if b then
						self._fin = true
						local barrier = PHYSICS.GetHavokBodyBarrierInfo(he)
						--Game:Print("barrier == "..barrier)
						if barrier == 1 then
							GObjects:ToKill(actor)
							return
						end

						--if d < 1 then d = 1 end
						actor:FlyTo(actor.Pos.X,actor.Pos.Y + d*0.5,actor.Pos.Z)
						return
					end
				end
				local b,d,x,y,z,nx,ny,nz,he,e = WORLD.LineTraceFixedGeom(actor.Pos.X,actor.Pos.Y,actor.Pos.Z, actor.Pos.X-v.X*2.0,actor.Pos.Y-v.Y*2.0,actor.Pos.Z-v.Z*2.0)
				if b then
					 --DEBUG10 = x + nx DEBUG11 = y + ny DEBUG12 = z + nz
					 --DEBUG13 = x DEBUG14 = y DEBUG15 = z
					--if ny < 0 then
					--	actor:FlyForward(actor._distToEnd - actor._distStart + 0.5, math.random(-60,60))
					--	Game:Print("fly another dir")
					--	Game.freezeUpdate = true
					--else
						local mul = d * 1.2
						actor:FlyTo(x + nx*mul,y + ny*mul ,z + nz*mul)
						--if debugMarek then Game:Print("fly to normal") end
					--end
				end
			end
			self._lastPosX = actor.Pos.X
			self._lastPosY = actor.Pos.Y
			self._lastPosZ = actor.Pos.Z
		end
	end;

	OnRelease = function(self, brain)
		brain._batfly = false
	end;

	Evaluate = function(self, brain)
		if brain._batfly then
			return 0.2
		end
		return 0.0
	end
}

}