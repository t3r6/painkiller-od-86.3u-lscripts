o._CustomAiStates.BatAttack = {
	name = "BatAttack",
	active = false,
	
	OnInit = function(self, brain) -- dodac delay pomiedzy atakami
		self.active = true
		local actor = brain._Objactor
		if not brain.r_closestEnemy then
		else
			--local x,y,z = ENTITY.PO_GetPawnHeadPos(brain.r_closestEnemy._Entity)
			--actor:FlyTo(x,y,z)
			actor:FlyTo(brain.r_closestEnemy.Pos.X,brain.r_closestEnemy.Pos.Y + 1.3,brain.r_closestEnemy.Pos.Z)
		end
		self.timerDelay = 0
		--if debugMarek then Game:Print("start atak") end
		self._lastPosX = actor.Pos.X
		self._lastPosY = actor.Pos.Y
		self._lastPosZ = actor.Pos.Z
	end;
	
	
	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		local aiParams = actor.AiParams
		if (brain.r_closestEnemy) then
			local dist = Dist3D(brain.r_closestEnemy.Pos.X,brain.r_closestEnemy.Pos.Y + 1.3,brain.r_closestEnemy.Pos.Z, actor.Pos.X,actor.Pos.Y,actor.Pos.Z)
			if dist <= aiParams.attackRange then
				if self.timerDelay <= 0 then
					Player:OnDamage(aiParams.weaponDamage * FRand(0.6, 1.4),actor,0)
					self.timerDelay = math.random(7,12)
				else
					self.timerDelay = self.timerDelay - 1
				end
			else
				if math.random(100) < 5 then
					--if debugMarek then Game:Print("fly to AGAIN") end
					actor:FlyTo(brain.r_closestEnemy.Pos.X,brain.r_closestEnemy.Pos.Y + 1.3,brain.r_closestEnemy.Pos.Z)
				end
			end
		end
		if not actor._isWalking then
			brain._landAfterAttack = true
			--Game:Print("koniec ataku")
		else
			if (math.random(100) < aiParams.collisionCheckSpeed) then
				local v = Vector:New(self._lastPosX - actor.Pos.X, self._lastPosY - actor.Pos.Y, self._lastPosZ - actor.Pos.Z)

				v:Normalize()
				--DEBUG1 = actor.Pos.X DEBUG2 = actor.Pos.Y DEBUG3 = actor.Pos.Z
				--DEBUG4 = actor.Pos.X-v.X*2 DEBUG5 = actor.Pos.Y-v.Y*2 DEBUG6 = actor.Pos.Z-v.Z*2

				local b,d,x,y,z,nx,ny,nz,he,e = WORLD.LineTraceFixedGeom(actor.Pos.X,actor.Pos.Y,actor.Pos.Z, actor.Pos.X-v.X*2.0,actor.Pos.Y-v.Y*2.0,actor.Pos.Z-v.Z*2.0)
				if b then
					brain._landAfterAttack = true
				end
			end
			self._lastPosX = actor.Pos.X
			self._lastPosY = actor.Pos.Y
			self._lastPosZ = actor.Pos.Z
		end
	end;
	
	OnRelease = function(self, brain)
		brain._batfly = true
		brain._landAfterAttack = true
		brain._batflySndSrc = Vector:New(Player.Pos.X + FRand(1,2), Player.Pos.Y, Player.Pos.Z + FRand(1,2))
		self.active = false
	end;
	
	Evaluate = function(self, brain)
		if (brain.r_closestEnemy or self.active) and not brain._landAfterAttack then
			return 0.6
		end
		return 0.0
	end
}

--------------------------
o._CustomAiStates.BatIdle = {
	name = "BatIdle",
	active = false,
	
	OnInit = function(self, brain)
		self.delayBetweenAttacks = math.random(5, 150)
	end;
	
	OnUpdate = function(self, brain)
		if self.delayBetweenAttacks > 0 then
			self.delayBetweenAttacks = self.delayBetweenAttacks - 1
		else
			brain._landAfterAttack = false
		end
	end;
	
	Evaluate = function(self, brain)
		return 0.01
	end
}