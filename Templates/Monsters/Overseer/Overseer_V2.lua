function Overseer_V2:CustomOnDeath()
	if self._rtfx then
		PARTICLE.Die(self._rtfx)
		self._rtfx = nil
	end
	ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
	local brain = self._AIBrain
	if brain.Objhostage2 then
		for i,oh in brain.Objhostage2 do
			MDL.SetPinnedJoint(oh._Entity, brain._JointH[i], false)
			oh._locked = nil
			oh._pinnedByAI = nil
			if self._bindedRagdollFX[i] then
				for i,v in self._bindedRagdollFX[i] do
					PARTICLE.Die(v)
				end
			end
			if self._bindedRagdollSound[i] then
				local e = ENTITY.GetPtrByIndex(self._bindedRagdollSound[i])
				if e then
					ENTITY.Release(e)
				end
			end
		end
		brain.Objhostage2 = nil
		self._bindedRagdollFX = nil
		self._bindedRagdollSound = nil
	end
end


function Overseer_V2:Take()
	--Game:Print("start trzymania: take")
    local brain = self._AIBrain
    if brain.Objhostage2 then
		local aiParams = self.AiParams

		self._holdBastardPos = {}
		self._bindedRagdollSound = {}
		self._bindedRagdollFX = {}
		brain._JointH = {}
		for i,oh in brain.Objhostage2 do
			local x,y,z = self:GetJointPos(aiParams.holdJointSrc)
			local x2,y2,z2 = oh:GetJointPos(aiParams.holdJointDst)

			brain._JointH[i] = MDL.GetJointIndex(oh._Entity, aiParams.holdJointDst)

			if brain._JointH[i] > 0 then
				if debugMarek then
					self.DEBUGl4 = x
					self.DEBUGl5 = y
					self.DEBUGl6 = z

					self.DEBUGl1 = x2
					self.DEBUGl2 = y2
					self.DEBUGl3 = z2
				end

				MDL.SetRagdollLinearDamping(oh._Entity, aiParams.hostagesRagdollDamping)
				MDL.SetRagdollAngularDamping(oh._Entity, aiParams.hostagesRagdollDamping)
				MDL.ApplyVelocitiesToAllJoints(oh._Entity, 0,0,0, 0,0,0)

				MDL.SetPinnedJoint(oh._Entity, brain._JointH[i], true)
				MDL.SetPinned(oh._Entity, true)
				self._test = true

				if self.AiParams.rotateRagdollToPlayer then
					local v = Vector:New(Player._groundx - x2, Player._groundy - y2, Player._groundz - z2)
					v:Normalize()
					local angle = math.atan2(v.X, v.Z)
					if aiParams.throwRagdollRotationInterpolation then
						self._qsrc = Quaternion:New(MDL.GetJointRotation(oh._Entity, brain._JointH[i]))
						self._qdst = Quaternion:New_FromEuler(0, angle, 0)
						self._qrot = 0.0
					else
						self._angleRagdoll = angle
						MDL.ApplyRotationToJoint(oh._Entity, brain._JointH[i],0, angle, 0)
					end
				else
					if aiParams.throwRagdollRotationInterpolation then
						self._qsrc = Quaternion:New(MDL.GetJointRotation(oh._Entity, brain._JointH[i]))
						self._qdst = Quaternion:New(1,0,0,0)
						self._qrot = 0.0
					else
						MDL.ApplyRotationToJoint(oh._Entity, brain._JointH[i], 1, 0, 0, 0)
					end
				end

				self._holdBastardPos[i] = Vector:New(x2,y2,z2)
				self._bindedRagdollFX[i] = {}
				if aiParams.bindedRagdollFX and oh.s_SubClass.DeathJoints then
					for j,v in oh.s_SubClass.DeathJoints do
						--if math.random(100) < 60 then
							local fx = oh:BindFX(aiParams.bindedRagdollFX.name,aiParams.bindedRagdollFX.scale,v)
							table.insert(self._bindedRagdollFX[i], fx)
						--end
					end
					local snd
					snd, self._bindedRagdollSound[i] = oh:BindSound("actor/leper_monk/lepper-charm-loop",5,20,true, MDL.GetJointIndex(oh._Entity,"root"))
					local sndPtr = SND.GetSound3DPtr(snd)
					SOUND3D.SetVolume(sndPtr, 0, 0)
					SOUND3D.SetVolume(sndPtr, 100, 2.0)
				end
				oh._pinnedByAI = true

			else
				--Game:Print("missed!")
				oh._locked = nil
				oh = nil
			end
		end
    end
end

function Overseer_V2:OnTick(delta)
    if not self.AIenabled then return end
	local jjoint = MDL.GetJointIndex(self._Entity, "k_szyja")
	MDL.ApplyJointRotation(self._Entity, jjoint , math.pi/300*self.__oc ,0,0)
	self.__oc =self.__oc +1
	if self.__oc >600 then self.__oc = 0 end

	if self._holdBastardPos then
		for i,v in self._holdBastardPos do
			local brain = self._AIBrain
			local aiParams = self.AiParams
			MDL.ApplyPositionToJoint(brain.Objhostage2[i]._Entity, brain._JointH[i], v.X, v.Y, v.Z)
			v.Y = v.Y + delta * aiParams.ragdollLiftSpeed
			if aiParams.throwRagdollRotationInterpolation then
				if aiParams.ragdollLiftRotationSpeed then
					self._qrot = self._qrot + delta * aiParams.ragdollLiftRotationSpeed
				end
				if self._qrot < 1.0 then
					--Game:Print("interpolacja quaternionow "..self._qrot)
					-- interpolacja quaternionow
					local qtemp = Quaternion:New(1,0,0,0)
					local flip = false
					local coeff0
					local coeff1
					local qdot = self._qsrc.X * self._qdst.X + self._qsrc.Y * self._qdst.Y + self._qsrc.Z * self._qdst.Z + self._qsrc.W * self._qdst.W
					if qdot < 0 then
						flip = true
					end
					coeff0 = 1 - self._qrot
					coeff1 = self._qrot
					if flip then
						qtemp.X = self._qsrc.X*coeff0 - self._qdst.X*coeff1
						qtemp.Y = self._qsrc.Y*coeff0 - self._qdst.Y*coeff1
						qtemp.Z = self._qsrc.Z*coeff0 - self._qdst.Z*coeff1
						qtemp.W = self._qsrc.W*coeff0 - self._qdst.W*coeff1
					else
						qtemp.X = self._qsrc.X*coeff0 + self._qdst.X*coeff1
						qtemp.Y = self._qsrc.Y*coeff0 + self._qdst.Y*coeff1
						qtemp.Z = self._qsrc.Z*coeff0 + self._qdst.Z*coeff1
						qtemp.W = self._qsrc.W*coeff0 + self._qdst.W*coeff1
					end
					qtemp:Normalize()
					MDL.ApplyRotationToJoint(brain.Objhostage2[i]._Entity, brain._JointH[i], qtemp.W, qtemp.X, qtemp.Y, qtemp.Z)
				else
					MDL.ApplyRotationToJoint(brain.Objhostage2[i]._Entity, brain._JointH[i], self._qdst.W,self._qdst.X,self._qdst.Y,self._qdst.Z)	-- moze pozniej do oryginalnej rot jointa?
				end
			else
				if aiParams.rotateRagdollToPlayer then
					MDL.ApplyRotationToJoint(brain.Objhostage2[i]._Entity, brain._JointH[i], 0, self._angleRagdoll, 0)
				else
					MDL.ApplyRotationToJoint(brain.Objhostage2[i]._Entity, brain._JointH[i], 1,0,0,0)	-- moze pozniej do oryginalnej rot jointa?
				end
			end

			if self._test then
				MDL.SetPinned(brain.Objhostage2[i]._Entity, false)
				MDL.SetPinnedJoint(brain.Objhostage2[i]._Entity, brain._JointH[i], true)
			end
		end
		if self._test then
			self._test = false
		end
	end
end

function Overseer_V2:ReleaseHostage(index)

	local brain = self._AIBrain
    if brain.Objhostage2[index] then
		MDL.SetPinnedJoint(brain.Objhostage2[index]._Entity, brain._JointH[index], false)
		brain.Objhostage2[index]._locked = nil
		brain.Objhostage2[index]._pinnedByAI = nil
		brain.Objhostage2[index] = nil
		if self._holdBastardPos then
			self._holdBastardPos[index] = nil
		end
    end

	if self.bindedRagdollFX then
		if self._bindedRagdollFX[index] then
			for j,r in self._bindedRagdollFX[index] do
				PARTICLE.Die(r)
			end
			self._bindedRagdollFX[index] = nil
		end
	end

	if self._bindedRagdollSound then
		if self._bindedRagdollSound[index] then
			local e = ENTITY.GetPtrByIndex(self._bindedRagdollSound[index])
			if e then
				ENTITY.Release(e)
			end
			self._bindedRagdollSound[index] = nil
		end
	end
end

function Overseer_V2._CustomAiStates.throwCorpse:OnInit(brain)
	local actor = brain._Objactor
	local aiParams = actor.AiParams
	--Game:Print("start trzymanie")
	actor:Stop()
	actor:SetAnim("attack3", false)
	actor._rtfx = actor:BindFX(aiParams.ragdollThrowFX,aiParams.ragdollThrowFXScale,"RightHand")
	actor._disableHits = true
	self.active = true
	if brain.Objhostage2 then
		for i,oh in brain.Objhostage2 do
			oh.enableGibWhenHPBelow = nil
		end
	end
end

function Overseer_V2._CustomAiStates.throwCorpse:OnUpdate(brain)
	local actor = brain._Objactor
	local aiParams = actor.AiParams

	if self._animating then
		if not actor._isAnimating or actor.Animation ~= self._animating then
			self.active = false
			self._animating = nil
		end
		return
	end

	if brain.Objhostage2 then
		for i,oh in brain.Objhostage2 do
			if oh._deathTimer and oh._deathTimer > 2 then
				oh._deathTimer = oh._deathTimer + 1

				if oh.Pinned then
					if debugMarek then Game:Print("ktos przybil kolkiem kolesia!") end
					brain._usableHostages = brain._usableHostages - 1
					
					actor:ReleaseHostage(i)
				end
			else
				if debugMarek then Game:Print("death timer too low!") end
				brain._usableHostages = brain._usableHostages -1
				
				actor:ReleaseHostage(i)
			end
		end
		if brain._usableHostages == 0 then
			actor:SetIdle()
			self.active = false
			return
		end
	end

	if not actor._isAnimating or actor.Animation ~= "attack3" then
		self.active = false
	end

	brain._lastThrowTime = brain._currentTime
end

function Overseer_V2._CustomAiStates.throwCorpse:OnRelease(brain)
	local actor = brain._Objactor
	local aiParams = actor.AiParams
	actor._holdBastardPos = nil
	self._animating = nil
    if brain.Objhostage2 then
		for i,oh in brain.Objhostage2 do
			MDL.SetPinnedJoint(oh._Entity, brain._JointH[i], false)
			oh._locked = nil
			oh._pinnedByAI = nil
			oh = nil
		end
		brain.Objhostage2 = nil
    end
    if actor._rtfx then
		PARTICLE.Die(actor._rtfx)
		actor._rtfx = nil
    end
    if actor._bindedRagdollFX then
		for i,v in actor._bindedRagdollFX do
			for j,r in v do
				PARTICLE.Die(r)
			end
		end
		actor._bindedRagdollFX = nil
	end

	if actor._bindedRagdollSound then
		for i,v in actor._bindedRagdollSound do
			local e = ENTITY.GetPtrByIndex(actor._bindedRagdollSound[i])
			if e then
				ENTITY.Release(e)
			end
		end
		actor._bindedRagdollSound = nil
	end

	self.active = false
	--Game:Print("koniec trzymania release")
	actor._disableHits = false
end

function Overseer_V2._CustomAiStates.throwCorpse:Evaluate(brain)
	-- tu trzeba spr. czy jest ragdoll miedzy playerem a soba i mozna nim rzucic
	if self.active then
		return 0.81
	else
		local actor = brain._Objactor
		local aiParams = actor.AiParams
		if brain._seeEnemy and not actor.weaponaway and brain._distToNearestEnemy > aiParams.throwRangeMin and brain._distToNearestEnemy < aiParams.throwRangeMax
			and math.random(100) < aiParams.throwChance and not brain.Objhostage2 and not actor._hitDelay then
			if brain._lastThrowTime + aiParams.minDelayBetweenThrow < brain._currentTime then
				local maxDist = aiParams.ragdollToThrowDistSearch
				local maxDistDeadBody = aiParams.ragdollToThrowDistSearch
				local candidates = {}
				local actorsElements = Actors.Elements
				local actorsCount = Actors.Count
				for i=1,actorsCount do
					local v = actorsElements[i]
					if v.Health <= 0 then
						if not v._locked and not v._gibbed and not v.Pinned and (not v.NotCountable or v.Model == "dead_body") and v._enabledRD then
							-- get velocity of joint, zeby lezacego ragdola bral, a nie lecacego
							local j  = MDL.GetJointIndex(v._Entity, aiParams.holdJointDst)
							if not j or j < 0 then return 0 end
							local _velocityx,_velocityy,_velocityz,_velocity = MDL.GetVelocitiesFromJoint(v._Entity, j)

							local x,y,z = MDL.GetJointPos(v._Entity,j)
							local dist = Dist3D(x,y,z, actor._groundx,actor._groundy,actor._groundz)

						Game:Print(actor._Name.." possible target "..v._Name)
							if _velocity < 1.0 and ((dist < maxDist) or (v.Model == "dead_body" and dist < maxDistDeadBody)) then
								if debugMarek then
									Game:Print(actor._Name.."possible target1"..v._Name)
									actor.d1 = actor._groundx
									actor.d2 = actor._groundy + 1.5
									actor.d3 = actor._groundz
									actor.d4 = x
									actor.d5 = y
									actor.d6 = z
								end
								local b = false,d,x,y,z
								if not aiParams.seeThruWalls then
									b,d,x,y,z = WORLD.LineTraceFixedGeom(actor._groundx,actor._groundy + 1.5, actor._groundz, x,y,z)
								end
								if not b then
									--if debugMarek then Game:Print("possible target2") end
									local x,y,z = v:GetJointPos(aiParams.holdJointDst)
									local b = WORLD.LineTraceFixedGeom(x,y,z, x,y + 3.0,z)
									if not b then
										table.insert(candidates, {v, dist})
									else
										--if debugMarek then Game:Print(actor._Name.."niemogly by go podniesc, bo niski sufit") end
									end
								else
									--if debugMarek then Game:Print(actor._Name.."nie widzi ragdola: "..v._Name) end
								end
							end
						--[[else
							if v._locked then
								Game:Print("locked")
							end
							if v._gibbed then
								Game:Print("gibbed")
							end
							if v.Pinned then
								Game:Print("gibbed")
							end
							if v.NotCountable then
								Game:Print("nc")
							end
							if not v._enabledRD then
								Game:Print("not rg")
							end--]]
						end
					end
				end
				if candidates[1] then
					local n = table.getn(candidates)
					table.sort(candidates, function(a,b) return a[2]<b[2] end)
					if not brain.Objhostage2 then
						brain.Objhostage2 = {}
						brain._usableHostages = 0
					end
					for i=1,n and actor.MaxThrowCorpses do
						if candidates[i] then
							table.insert(brain.Objhostage2, candidates[i][1])
							candidates[i]._locked = true
							brain._usableHostages = brain._usableHostages + 1
						end
					end
					return 0.81
				end
			end
		end
	end
	return 0.0
end

function Overseer_V2:ThrowRagdoll()
	local brain = self._AIBrain
	local aiParams = self.AiParams

	for i,oh in brain.Objhostage2 do
		local x,y,z

		local v = Vector:New(Player._groundx - self._holdBastardPos[i].X, Player._groundy - self._holdBastardPos[i].Y, Player._groundz - self._holdBastardPos[i].Z)
		local distToTarget = v:Len()
		v:Normalize()
		local angle = math.atan2(v.Z, v.X)

		if aiParams.throwRagdollAngle then
			x,y,z = CalcThrowVectorGivenAngle(distToTarget - aiParams.throwRagdollDistMinus, aiParams.throwRagdollAngle, angle, Player._groundy + 1.6 - self._holdBastardPos[i].Y)
		else
			x,y,z = CalcThrowVectorGivenVelocity(distToTarget - aiParams.throwRagdollDistMinus, aiParams.throwRagdollVelocity, angle, Player._groundy + 1.6 - self._holdBastardPos[i].Y, math.pi/2)
		end

		MDL.SetPinnedJoint(oh._Entity, brain._JointH[i], false)

		oh.RagdollCollDamage = aiParams.damageByThrowenRagdoll

		-- fake: zeby lepiej wygladalo, glowie wieksza predkosc
		MDL.ApplyVelocitiesToAllJoints(oh._Entity, x,y,z, 0,0,0)
		local mul = 1.8
		MDL.ApplyVelocitiesToJoint(oh._Entity, brain._JointH[i], x*mul,y*mul,z*mul, 0,0,0)
		--
		if oh._deathTimer < 200 then
			oh._deathTimer = oh._deathTimer + FRand(60,70)
		end
		oh:BindSound("actor/devilmonk/devil_swish1", 24, 60, false)
		oh._locked = nil
		oh._pinnedByAI = nil
	end
	self._holdBastardPos = nil
	brain.Objhostage2 = nil

    if self._rtfx then
		PARTICLE.Die(self._rtfx)
		self._rtfx = nil
    end

    if self._bindedRagdollFX then
		for i,v in self._bindedRagdollFX do
			for j,r in v do
				PARTICLE.Die(r)
			end
		end
	end

	if self._bindedRagdollSound then
		for i,v in self._bindedRagdollSound do
			local e = ENTITY.GetPtrByIndex(self._bindedRagdollSound[i])
			if e then
				ENTITY.Release(e)
			end
		end
		self._bindedRagdollSound = nil
	end
end