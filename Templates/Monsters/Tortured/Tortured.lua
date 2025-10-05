function Tortured:OnInitTemplate()
    self:SetAIBrain()
    self._AIBrain._lastThrowTime = FRand(-4, 0.5)

    self._lastTimeChangeAnim = 0
    self._changeAnimIn = FRand(20.0, 50.0)	-- sec.
end

function Tortured:OnPrecache()
    Cache:PrecacheItem("Tang.CItem")
    Cache:PrecacheParticleFX("pochodnia_flame3")
Cache:PrecacheParticleFX("Tortured_blood")
Cache:PrecacheParticleFX("Tortured_blood2")
end


function Tortured:CustomOnDeath()
	if self._proc then
		GObjects:ToKill(self._proc)
		self._proc = nil
	end

end



function Tortured:OnCreateEntity()
		self:BindFX("Tortured_blood",0.6,"r_p_bark",-0.2,0,0)
		self:BindFX("Tortured_blood",0.6,"r_l_bark",0.2,0,0)
		self:BindSound("actor/mw_tortured/tortured_loop",2,20,true)
end


function Tortured:OnTick()
	if self._bindedLight then
		local l = Templates[self.s_SubClass.Light.template]
		local rnd = FRand(0.67, 1.0)
		local i = l.Intensity
		LIGHT.SetIntensity(self._bindedLight._Entity, i * rnd)
		local f = l.StartFalloff * rnd
		local radius = l.Range * rnd
		LIGHT.SetFalloff(self._bindedLight._Entity,f,radius)
	end
end

function o:OnThrow(x,y,z)
    local v = Vector:New(x,y,z)
    v:Normalize()
	local q = Quaternion:New_FromNormalX(v.X, v.Y, v.Z)
    q:ToEntity(self._objTakenToThrow._Entity)
    self:BindFX("Tortured_blood2",0.75,"r_l_bark",-0.2,-0.2,0.5)
end


o._CustomAiStates = {

spikesAttack = {
	_lastTimeAttack = 0,
	name = "spikesAttack",
	attackAnimation = "atak2",

	OnInit = function(self, brain)
		local actor = brain._Objactor
		actor:FullStop()
		actor:RotateToVector(Player._groundx,Player._groundy,Player._groundz, true)

		actor:SetAnim(self.attackAnimation, false)
		self.active = true
	end;

	OnUpdate = function(self, brain)
		local actor = brain._Objactor
		if not actor._isAnimating then
			self.active = false
		else
			if actor.Animation == self.attackAnimation then
				self.active = true
			else
				self.active = false
			end
		end
		self._lastTimeAttack = brain._currentTime
	end;

	OnRelease = function(self, brain)
		self.active = false
	end;

	Evaluate = function(self, brain)
		if self.active then
			return 0.61
		end
		local actor = brain._Objactor
		if self._lastTimeAttack + 0.3 < brain._currentTime and brain._distToNearestEnemy < actor.AiParams.secondattackRange and brain._seeEnemy then
			if actor._state == "ATTACKING" then
				return 0.0
			end
			return 0.8
		end
		return 0.0
	end
}

}