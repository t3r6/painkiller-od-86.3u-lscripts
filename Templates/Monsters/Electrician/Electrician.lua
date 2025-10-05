function o:OnPrecache()
	Cache:PrecacheSounds({"actor/mw_electrician/electrician_loop1","actor/mw_electrician/electrician_loop2"})
	Cache:PrecacheTrail("particles/trailelectrician")
end

function Electrician:OnInitTemplate()
	self:SetAIBrain()
	self._AIBrain._lastLightDamageTime = 0
end

function Electrician:OnCreateEntity()
	self._AIBrain._lastThrowTime = FRand(-4, -1)
	local joint = MDL.GetJointIndex(self._Entity, self.s_SubClass.ragdollJoint)
	self:BindSound("actor/mw_electrician/electrician_loop1",4,20,true,joint)
	self:BindSound("actor/mw_electrician/electrician_loop2",4,20,true,joint)
	self._dest = false
end

function Electrician:OnSetAnim(anim)
	if anim == "attack3" then
		self._lightFXTimer = -1
	end
end

function o:startfx()
	self._dpatr={}
	for i,v in self.s_SubClass.attjoints do
		self._dpatr[i]=self:BindFX('electrician_attack',0.4,i,nil,nil,nil,-1)
	end
end

function o:endfx()
	if self._dpatr then
		for i,v in self.s_SubClass.attjoints do
			PARTICLE.Die(self._dpatr[i])
		end
		self._dpatr=nil
	end
end

function o:Setydest(wh)
	self._ydest=wh
end

function o:CustomOnDamage()
	if type == AttackTypes.Electro then
		return true
	end
end

function o:CustomOnDeath()
	self:endfx()
end

function o:GetDest()
	self._dest = true
	local brain = self._AIBrain
	if brain._enemyLastSeenPoint and brain._enemyLastSeenPoint.X then
		self._Destx, self._Desty, self._Destz = brain._enemyLastSeenPoint.X,brain._enemyLastSeenPoint.Y,brain._enemyLastSeenPoint.Z
	else
		self._Destx, self._Desty, self._Destz = brain.r_closestEnemy.Pos.X,brain.r_closestEnemy.Pos.Y,brain.r_closestEnemy.Pos.Z
	end
end

function o:Render()
	if self.Animation == "attack3" and self.Health>0 and self._dest then
		local Joint = MDL.GetJointIndex(self._Entity, "weapon_light_joint")
		local srcx, srcy, srcz = MDL.TransformPointByJoint(self._Entity, Joint, 0.02,-0.25,0)
		local yd = self._Desty + self._ydest
	 	R3D.DrawSprite1DOF(srcx,srcy,srcz,(self._Destx-srcx)*5+self._Destx,(yd-srcy)*5+yd,(self._Destz-srcz)*5+self._Destz,1.5,R3D.RGB(255,255,255),"particles/trailelectrician")
	end
end

function o:CustomUpdate()
	if self.Animation == "attack3" and self.Health > 0 and self._dest then
		local Joint = MDL.GetJointIndex(self._Entity, "weapon_light_joint")
		local srcx, srcy, srcz = MDL.TransformPointByJoint(self._Entity, Joint, 0.02,-0.25,0)
		local yd = self._Desty + self._ydest
		local b,d,tx,ty,tz,nx,ny,nz,he,e = WORLD.LineTrace(srcx,srcy,srcz,(self._Destx-srcx)*5+self._Destx,(yd-srcy)*5+yd,(self._Destz-srcz)*5+self._Destz)
		if b and e and e ~= self._Entity then
			local obj = EntityToObject[e]
			if obj then
				if self._AIBrain._lastLightDamageTime < self._AIBrain._currentTime then
					self._AIBrain._lastLightDamageTime = self._AIBrain._currentTime + 0.3
					if obj.OnDamage then obj:OnDamage(self.AiParams.laserdamage,self,AttackTypes.Laser,tx,ty,tz,nx,ny,nz) end
				end
			end
			if self._lightFXTimer < 0 then
				ENTITY.SpawnDecal(e,'electro',tx,ty,tz,nx,ny,nz)
				AddPFX("FX_rexplode1", 0.1,Vector:New(tx,ty,tz)) --FX_pain_elektro
				self._lightFXTimer = 2
			else
				self._lightFXTimer = self._lightFXTimer - 1
			end
		end
	end
end

o._CustomAiStates = {

lightAttack = {
	name = "lightAttack",
	delayRandom = FRand(3,6),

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
}

}