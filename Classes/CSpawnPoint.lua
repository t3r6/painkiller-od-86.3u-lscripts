--============================================================================
-- SpawnPoint class
--============================================================================
CSpawnPoint =
{
    GroupCount = 1,
    GroupDelay = 3,
    GroupSize = 1,
    EachDelay = 0.5,
    StartDelay = 0,
    SpawnFX = "MonsterSpawn.CAction",
    NotCountable = false,
    Actions = {
        OnLastMonsterDie = {}
    },
    Pos = Vector:New(0,0,0),
    _SpawnCount = 0,
    _IvCnt = 0,
    _Class = "CSpawnPoint",
	_SpawnedMonsters = Array:New(),
    _SpawnedMonstersCount = 0,
    _SpawnedMonstersCountActual = 0,
	_MonstersQueue = Array:New()
}
Inherit(CSpawnPoint,CObject)
--============================================================================
function CSpawnPoint:OnClone(old)
    if old == CSpawnPoint then
        self.Pos = OppositeToCamera()
    else
        self.Pos.X = old.Pos.X - 0.5
        self.Pos.Z = old.Pos.Z - 0.5
    end
end
--============================================================================
function CSpawnPoint:Apply(old)
    self._IvCnt = self.StartDelay
    if self.EachDelay < 0.5 then self.EachDelay = 0.5 end
end
--============================================================================
function CSpawnPoint:Tick(delta)
    if not self._Launched then return end

    if self.GroupDelay < 0 and self._SpawnedMonstersCount > 0 then
        self._IvCnt = -self.GroupDelay
    end

    if Game.BulletTime then
        delta = delta * INP.GetTimeMultiplier()
    end

    self._IvCnt = self._IvCnt - delta
    if self._IvCnt < 0 then
		if self._SpawnCount < self.GroupCount  then
			self._SpawnedMonstersCount = self._SpawnedMonstersCount + self.GroupSize
			self._MonstersQueue:Add({self.GroupSize, 0})
			self._IvCnt = self.GroupDelay
			self._SpawnCount = self._SpawnCount + 1
		else
			self.Tick = self.TickSpawn
		end
	end

	local i = 1
	while i <= self._MonstersQueue.Count do
		local v = self._MonstersQueue.Elements[i]
		v[2] = v[2] - delta
		if v[2] < 0 then
			v[1] = v[1] - 1
			self:Spawn()
			if v[1] <= 0 then
				self._MonstersQueue:FastRemove(v)
				if self._MonstersQueue.Count == 0 then
					if self._SpawnCount >= self.GroupCount then
						GObjects.TickListRest:FastRemove(self)
						return
					end
					break
				end
			else
				v[2] = self.EachDelay
				i = i + 1
			end
		else
			i = i + 1
		end
	end
end

function CSpawnPoint:TickSpawn(delta)
    if Game.BulletTime then
        delta = delta * INP.GetTimeMultiplier()
    end

	local i = 1
	while i <= self._MonstersQueue.Count do
		local v = self._MonstersQueue.Elements[i]
		v[2] = v[2] - delta
		if v[2] < 0 then
			v[1] = v[1] - 1
			self:Spawn()
			if v[1] <= 0 then
				self._MonstersQueue:FastRemove(v)
				if self._MonstersQueue.Count == 0 then
					if self._SpawnCount >= self.GroupCount then
						GObjects.TickListRest:FastRemove(self)
						return
					end
					break
				end
			else
				v[2] = self.EachDelay
				i = i + 1
			end
		else
			i = i + 1
		end
	end
end
--============================================================================
-- to override
--============================================================================
--function CSpawnPoint:OnCheckStartupCondition()
--end
--============================================================================
function CSpawnPoint:OnSpawn(obj)
    --obj.Scale = FRand(0.8,1.2)
    if self.WalkArea ~= "" then
        obj.AiParams.walkArea = self.WalkArea
        --obj.AiParams.WalkAreaWhenAttack = true
    end
    if self._part then PARTICLE.Die(self._part) end
end
CSpawnPoint._OnSpawn = CSpawnPoint.OnSpawn
--============================================================================
function CSpawnPoint:OnTemplateDelete(obj)
	self._SpawnedMonstersCount = self._SpawnedMonstersCount - 1
	self._SpawnedMonsters:FastRemove(obj)

    if self._SpawnedMonstersCount <= 0 and self._SpawnCount >= self.GroupCount then
        if self.Actions then
            self:LaunchAction(self.Actions.OnLastMonsterDie)
        end
        GObjects:ToKill(self)
        return
    end
end
--============================================================================
function CSpawnPoint:AddToTables()
	GObjects.ClassLists[self._Class]:Add(self)
    if self._Timers and self._Timers.Count > 0 then GObjects.TimerList:Add(self) end
end

function CSpawnPoint:RemoveFromTables()
	GObjects.ClassLists[self._Class]:Remove(self)

    if self._Launched then
		GObjects.TickListRest:FastRemove(self)
	end

    GObjects.TimerList:FastRemove(self)
end