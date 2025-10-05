function o:OnApply()
	Lev._spawnSamaelCount = 0
end

function o:OnFinishAnim(anim)
	if anim == "swarm" then
		Lev._spawnSamaelCount = Lev._spawnSamaelCount + 1
		self.AiParams.throwAnim = "fireball"
		self.AiParams.throwRangeMin = 1
		self.AiParams.throwRangeMax = 300
		self.AiParams.ThrowableItem = "Sammael_Fireball.CItem"
		self.AiParams.throwVelOnly = true
		self.AiParams.throwDistMinus = 0
		self.AiParams.ThrowSpeed = 10
		self.AiParams.throwVelocity = 40
		self.AiParams.throwItemBindToOffset = Vector:New(0,0,0)
	end
end

function o:OnThrow(aX, aY,aZ, angle, pitch)
	if Lev._spawnSamaelCount < self.AiParams.spawnMax and self.AiParams.spawnChance > math.random(100) then
		self.AiParams.throwAnim = "swarm"
		return
	end
	self.AiParams.throwAnim = "fireball"
	self.AiParams.throwRangeMin = 1
	self.AiParams.throwRangeMax = 300
	self.AiParams.ThrowableItem = "Sammael_Fireball.CItem"
	self.AiParams.throwVelOnly = true
	self.AiParams.throwDistMinus = 0
	self.AiParams.ThrowSpeed = 10
	self.AiParams.throwVelocity = 40
	self.AiParams.throwItemBindToOffset = Vector:New(0,0,0)
end

function o:Spawn(count)
	local aiParams = self.AiParams
	local ax,ay,az = ENTITY.GetPosition(Player._Entity)
	local rnd = aiParams.spawnDistance
	for i=1, count do
		local a
		if math.random(2) == 1 then
			a = ax + FRand(rnd/2, rnd)
		else
			a = ax + FRand(-rnd, -rnd/2)
		end
		local b = az + FRand(-rnd, rnd)
		local zn,idx = WPT.GetClosest(a,ay,b)
		if idx > -1 then
			local xx,xy,xz = WPT.GetPosition(zn,idx)
			local obj = GObjects:Add(TempObjName(),CloneTemplate("MonstersSpawnPoint.CSpawnPoint"))
			obj.Pos.X = xx
			obj.Pos.Y = ay
			obj.Pos.Z = xz
			obj.SpawnFX = aiParams.spawnFX
			obj.SpawnTemplate = aiParams.spawn
			obj.NotCountable = true
			obj.GroupCount = 1
			obj:Apply()
			obj:OnLaunch()
		end
	end
end

o._CustomAiStates.Retreat = nil
o._CustomAiStates.Change = {
	name = "Change",
	active = false,
	state = 0,

	OnInit = function(self, brain)
		local actor = brain._Objactor
		self.active = true
		self.state = 1
		actor:SetAnim("angry",false)
	end;

	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		if actor.Animation ~= "angry" then
			actor._died = true
			actor._deathTimer = 1
		end
	end;

	OnRelease = function(self, brain)
		local actor = brain._Objactor
		GObjects:ToKill(actor)
	end;

	Evaluate = function(self, brain)
		local actor = brain._Objactor
		if actor._retreatTag or self.active then
			return 0.9
		end
		return 0
	end

}