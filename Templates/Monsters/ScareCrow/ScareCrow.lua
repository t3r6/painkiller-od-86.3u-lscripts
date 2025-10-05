function ScareCrow:OnInitTemplate()
    self:SetAIBrain()
end
function ScareCrow:BindTrails()
	if self._tr1 then
		ENTITY.Release(self._tr1)
		ENTITY.Release(self._tr2)
	end
	self._tr1= self:BindTrail('trail_zombie','joint27','scythe_c','scythe_knife')
	self._tr2= self:BindTrail('trail_zombie','l_hand','l_hook')
end

function ScareCrow:EndTrails()
	if self._tr1 then
		ENTITY.Release(self._tr1)
		self._tr1 = nil
		ENTITY.Release(self._tr2)
		self._tr2 = nil
	end
end

function o:OnCreateEntity()
	if not Lev.whirlnum then Lev.whirlnum=0 end
	self._timewhirl=math.random(self._minwhirltime,self._maxwhirltime)
end

function o:CustomUpdate()
	if not self.whirling then
		self._timewhirl	=self._timewhirl -1
	end
	if self._combustion > 0 then
		self._combustion = self._combustion - 1
	end
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type, nx, ny, nz)
	if not self._burning then
		if type == AttackTypes.Laser then
			self._combustion = self._combustion + 2
		elseif type == AttackTypes.Fire then
			self._combustion = self._combustion + 5
		end
		if self._combustion > 9 or type == AttackTypes.FlameThrower then
			self:Ignite()
		end
	end
	return false
end

function o:CustomOnDeath()
	self:EndTrails()
end

function o:CustomOnDeathDamage(he,x,y,z,obj, damage, type, nx, ny, nz)
	if not self._gibbed and not self._burning then
		if type == AttackTypes.Laser then
			self._combustion = self._combustion + 2
		elseif type == AttackTypes.Fire then
			self._combustion = self._combustion + 5
		end
		if self._combustion > 9 or type == AttackTypes.FlameThrower then
			self:Ignite()
		end
	end
	return false
end

function o:imme()
end

function o:spme()
	if Lev.whirlnum<2 then
	    local obj = AddObject("Spawn.CSpawnPoint",nil,self.Pos,nil,true)
		obj.ObjOwner = self
		obj.SpawnTemplate = string.format("ScareCrow_wirl.CActor",num)
	    obj.SpawnFX = "MonsterSpawn.CAction"
	    obj.StartDelay = 0
	    obj.GroupDelay = -1 -- czeka na smierc potwora
	    obj.GroupCount = 1
	    obj.GroupSize = 1
		obj.NotCountable = true
		obj.Spawn = function(s)
			local obj = s:_Spawn()
			obj.ObjOwner = self
			ENTITY.EnableDraw(obj._Entity, false)
			return obj
		end;
	    obj:Apply()
	    obj:OnLaunch()
	end
end

function o:OnFinishAnim(anim)
	if anim == "attack3" then
		self._whirling = nil
	end
end
-----------------
ScareCrow._CustomAiStates = {}

ScareCrow._CustomAiStates.whirl = {
	name = "whirl",
}
function ScareCrow._CustomAiStates.whirl:OnInit(brain)
	local actor = brain._Objactor
	if math.random (100) > actor.whirlchance then
		actor._timewhirl=math.random(actor._minwhirltime,actor._maxwhirltime)
		return
	end
	actor:Stop()
	self.active = true
	actor._whirling = true
	actor._state = "ATTACKING"
	actor:ForceAnim("attack3",true)
end

function ScareCrow._CustomAiStates.whirl:OnUpdate(brain)
end

function ScareCrow._CustomAiStates.whirl:OnRelease(brain)
	local actor = brain._Objactor
	actor:SetIdle()
	actor._timewhirl = math.random(actor._minwhirltime,actor._maxwhirltime)
	self.active = false
end

function ScareCrow._CustomAiStates.whirl:Evaluate(brain)
	local actor = brain._Objactor
	if actor._whirling then
		return 0.9
	elseif self.active then
		return 0
	end
	if actor._timewhirl < 1 and Lev.whirlnum < 2 then
		return 0.9
	end
	return 0
end
