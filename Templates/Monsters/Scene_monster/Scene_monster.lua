function Scene_monster:OnCreateEntity()
	self:BindSound("actor/mw_scenemonster/heart_beats",3,10,true)
end

function Scene_monster:OnInitTemplate()
    self:SetAIBrain()
end

function o:BindTrails()
	self._tr1= self:BindTrail('trail_kamyk','r_l_bark','l_ForeArm','l_hand')
	self._tr2= self:BindTrail('trail_kamyk','r_p_bark','r_ForeArm','r_hand')
end

function o:EndTrails()
	ENTITY.Release(self._tr1)
	self._tr1 = nil
	ENTITY.Release(self._tr2)
	self._tr2 = nil
end

function o:CustomUpdate()
	if self._combustion > 0 then
		self._combustion = self._combustion - 1
	end
end

function o:Ignite()
	if not self._burning then
		local p = Templates["PBurningObject.CProcess"]:New(self)
		p:Init()
		GObjects:Add(TempObjName(),p)
	end
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type)
	if IsExplosiveAttack[type] or type == AttackTypes.Demon or type == AttackTypes.OutOfLevel then
        return false
    end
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
	if he then
        local t,e,j = PHYSICS.GetHavokBodyInfo(he)
        local jName = MDL.GetJointName(e,j)
        if jName == "heart"  then
			return false
		end
	else
		if type == AttackTypes.Flamethrower or type == AttackTypes.Fire then
			return false
		end
	end
	return true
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