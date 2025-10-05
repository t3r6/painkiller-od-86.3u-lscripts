function Chopper_woman:OnInitTemplate()
    self:SetAIBrain()
    self._AIBrain._lastRollTime = FRand(-3,0)
end

function Chopper_woman:OnCreateEntity()
	self._rotator2 = self:BindSound("actor/mw_chopper_woman/rotator2",8,30,true)
	self._motor1 = self:BindSound("actor/mw_chopper_woman/motor1",8,30,true)
	self._motor2 = self:BindSound("actor/mw_chopper_woman/motor2",8,30,true)
	self._steam = self:BindSound("actor/mw_chopper_woman/steam",8,20,true)
end

function o:CustomUpdate()
	if Game.IsDemon then
		MDL.SetMeshVisibility(self._Entity, "propShape_2sided", false)
		self._updateChopperWeaponVisibility = true
	else
		if self._updateChopperWeaponVisibility then
			MDL.SetMeshVisibility(self._Entity, "propShape_2sided", true)
			self._updateChopperWeaponVisibility = nil
		end
	end
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type, nx, ny, nz)
	if type == AttackTypes.Demon then
		return false
	end
    if he then
        local t,e,j = PHYSICS.GetHavokBodyInfo(he)
        local jName = MDL.GetJointName(e,j)
		local s = self.s_SubClass
		if s.notBleedingJoints[jName] then
			local s = s.ParticlesDefinitions.hitEquipment
			local q
			if nz then
				q = Quaternion:New_FromNormal(-nx,-ny,-nz)
			end
			AddPFX(s.pfx,s.scale,Vector:New(x,y,z),q)
			return true
		end
	end
end

o.CustomOnDeathDamage = o.CustomOnDamage

function Chopper_woman:CustomOnDeath()
    ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
	if self._moveSnd then
		SOUND3D.SetVolume(self._moveSndPtr, 0, 0.3)
		ENTITY.SetTimeToDie(self._moveSnd, 0.3)
		self._moveSnd = nil
	end
	if self._rotator2 then
		ENTITY.Release(self._rotator2)
		self._rotator2 = nil
	end
	if self._motor1 then
		ENTITY.Release(self._motor1)
		self._motor1 = nil
	end
	if self._motor2 then
		ENTITY.Release(self._motor2)
		self._motor2 = nil
	end
	if self._steam then
		ENTITY.Release(self._steam)
		self._steam = nil
	end
end

function Chopper_woman:CustomOnGib()
	if not self._enabledRD then
		self:PlaySound("weapon_explosion")
		self:BindFX("weaponExplosion")
	end
end

function Chopper_woman:CustomOnSlow()
	MDL.SetMeshVisibility(self._Entity, "propShape_2sided", false)
	self.CustomUpdate = nil
end

function o:Whitesmoke()
	PARTICLE.Die(self._komkour1)
	self._komkour1	= self:BindFX("whitesmoke")
end

function o:Darksmoke()
	PARTICLE.Die(self._komkour1)
	self._komkour1	= self:BindFX("darksmoke")
end

Chopper_woman._CustomAiStates = {
	Runattack = {
		name = "Runattack",
		
		OnInit = function(self, brain)
			local actor = brain._Objactor
			local aiParams = actor.AiParams
			actor:Stop()

			self._throwed = true
			self.active = true
			self.mode = 0
			self.damageDelay = {}
			self.RotateSpeed = actor._randomizedParams.RotateSpeed
			actor:RotateToVector(brain._enemyLastSeenPoint.X, brain._enemyLastSeenPoint.Y, brain._enemyLastSeenPoint.Z, true)
		end;

		OnUpdate = function(self, brain)
			local actor = brain._Objactor
			local aiParams = actor.AiParams
			if self.mode == 0 then
			
				if actor:IsRotating() then return end
			
				actor._disableHits = true
				-- tu trace, czy nie trafi w sciane
				actor:SetAnim(aiParams.rollAnim, true)

				actor._moveSnd = actor:BindRandomSound("motor_acc3", nil, nil, nil, nil, true)
				self._moveSndPtr = SND.GetSound3DPtr(self._moveSnd)
				SOUND3D.SetVolume(self._moveSndPtr, 0, 0)
				SOUND3D.SetVolume(self._moveSndPtr, 100, 0.1)

				actor._moveWithAnimation = true
				self.mode = 1

				actor._proc = Templates["PMove.CProcess"]:New(actor, aiParams.rollSpeed * 3.0 * actor.SlowMod)
				-- mam skakac przed siebie... a nie w strone wroga
				actor:RotateToVector(brain._enemyLastSeenPoint.X, brain._enemyLastSeenPoint.Y, brain._enemyLastSeenPoint.Z, true)
				actor._proc:SetDir(Vector:New(brain._enemyLastSeenPoint.X - actor._groundx, 0, brain._enemyLastSeenPoint.Z - actor._groundz))
				self._oldPos = Clone(actor.Pos)
				self._distToGet = Dist2D(self._oldPos.X, self._oldPos.Z, brain._enemyLastSeenPoint.X, brain._enemyLastSeenPoint.Z) + 4.0
				if self._distToGet < 8 then
					self._distToGet	= 8
				end
				GObjects:Add(TempObjName(), actor._proc)
				actor.state = "ROLL"
				self.dist = 0
				self.lastPosX = actor._groundx
				self.lastPosZ = actor._groundz
				actor._randomizedParams.RotateSpeed = 2
			else
				self.dist = self.dist + Dist2D(actor._groundx, actor._groundz, self.lastPosX, self.lastPosZ)
				self.lastPosX = actor._groundx
				self.lastPosZ = actor._groundz
				--local dist = Dist3D(self._oldPos.X, self._oldPos.Y, self._oldPos.Z, actor._groundx, actor._groundy, actor._groundz)
				if self.dist > self._distToGet then
					actor._animLoop = false
				end
				if not actor._isAnimating or actor.Animation ~= aiParams.rollAnim then
					self.active = false
					--[[if actor._proc then
						GObjects:ToKill(actor._proc)
						actor._proc = nil
					end--]]
				else
					local cx,cy,cz = actor:GetJointPos("prop_axis")
					local angle = actor.angle
					local length = 3.0

					local sinA = math.sin(angle)
					local cosA = math.cos(angle)
					local v = Vector:New(sinA, 0, cosA)
					v:Normalize()

					local fx = v.X*length + cx
					local fy = v.Y*length + cy
					local fz = v.Z*length + cz

					cx = v.X*1.5 + cx
					cy = v.Y*1.2 + cy
					cz = v.Z*1.5 + cz

					local rv = Vector:New(cosA, 0, -sinA)
					rv:Normalize()

					local rx = rv.X
					local rz = rv.Z

					ENTITY.RemoveRagdollFromIntersectionSolver(actor._Entity)
					local b,d,x,y,z,nx,ny,nz,he,e = WORLD.LineTrace(cx-rx,cy-0.3,cz-rz,fx+rx,fy,fz+rz)
					ENTITY.AddRagdollToIntersectionSolver(actor._Entity)
					if b then
						local obj = EntityToObject[e]
						actor._animLoop = false
						if obj and obj.OnDamage then
							if not self.damageDelay[obj] then
								local damage = aiParams.rollDamage
								local gibDamage = obj.enableGibWhenHPBelow
								if gibDamage and damage >= obj.Health then
									obj.enableGibWhenHPBelow  = 0.01
								end
								self.damageDelay[obj] = 3
								obj:OnDamage(damage, self)
								obj.enableGibWhenHPBelow = gibDamage
								if obj == Player then
									actor:PlayRandomSound2D("damage")
								else
									actor:PlaySound("damage")
								end
							else
								self.damageDelay[obj] = self.damageDelay[obj] - 1
								if self.damageDelay[obj] <= 0 then self.damageDelay[obj] = nil end
							end
						end
						return
					else
						local cx,cy,cz = actor._groundx,actor._groundy + actor._SphereSize*2.1, actor._groundz
						local b,d,x,y,z,nx,ny,nz,he,e = WORLD.LineTraceFixedGeom(cx,cy,cz,fx,fy,fz)
						if b then
							self.active = false
							actor._disableHits = nil
							actor:PlaySound("crash")
							actor:OnDamage(aiParams.crashDamage, nil, AttackTypes.Physics)
							return
						end
					end
					if brain.r_closestEnemy then
						actor:RotateToVector(brain.r_closestEnemy._groundx, brain.r_closestEnemy._groundy, brain.r_closestEnemy._groundz, true)
						actor._proc:SetDir(Vector:New(fx - actor._groundx, 0, fz - actor._groundz))
					end
				end
			end
			brain._lastRollTime = brain._currentTime
		end;

		OnRelease = function(self, brain)
			local actor = brain._Objactor
			local aiParams = actor.AiParams
			actor._moveWithAnimation = nil
			brain._lastRollTime = brain._lastRollTime + FRand(0,1)
			self.active = false
			actor._disableHits = nil
			if actor._rollPFX then
				PARTICLE.Die(actor._rollPFX)
				actor._rollPFX = nil
			end
			if actor._moveSnd then
				SOUND3D.SetVolume(self._moveSndPtr, 0, 0.3)
				ENTITY.SetTimeToDie(actor._moveSnd, 0.3)
				actor._moveSnd = nil
			end
			if actor._proc then
				GObjects:ToKill(actor._proc)
				actor._proc = nil
			end
			actor._randomizedParams.RotateSpeed = self.RotateSpeed
		end; 

		Evaluate = function(self, brain)
			if self.active then
				return 0.69
			else
				if brain.r_closestEnemy then
					local actor = brain._Objactor
					local aiParams = actor.AiParams
					if brain._lastRollTime + aiParams.minDelayBetweenRoll < brain._currentTime and not actor._rotatingWithAnim then
						if brain._distToNearestEnemy < aiParams.rollRangeMax and brain._distToNearestEnemy > aiParams.rollRangeMin then
							--if math.random(100) < (8 - brain.r_closestEnemy._velocity) * 5 then
							--Game:Print("roll "..brain._distToNearestEnemy)
							return 0.56
							--end
						end
					end
				end
			end
			return 0
		end
	}
}