function Valkyra:OnCreateEntity()
	self:BindFX("smoke")
	self._AIBrain._lastThrowTime = FRand(-3, 3)
end

function o:OnPrecache()
	Cache:PrecacheParticleFX("masoburn")
end

function Valkyra:OnInitTemplate()
    self:SetAIBrain()
end

function Valkyra:CustomOnDeathAfterRagdoll()
    ENTITY.UnregisterAllChildren(self._Entity, ETypes.ParticleFX)
	local tdj = self.s_SubClass.DeathJoints
    if tdj then
        local size = self.burnPFXSize
        for i=1,table.getn(tdj) do
            self:BindFX(self.burnPFX, size, tdj[i])
        end
    end
	if not self._gibbed then
		self:BindFX("warp")
	end
end

o.CustomOnGib = o.CustomOnDeathAfterRagdoll

function Valkyra:ShieldBlow(par3, par4)
	local br = self._AIBrain
	if br and br.r_closestEnemy and br.r_closestEnemy._Class == "CPlayer" then
		local aiParams = self.AiParams
		local dist = Dist3D(self._groundx, self._groundy, self._groundz, br.r_closestEnemy._groundx, br.r_closestEnemy._groundy, br.r_closestEnemy._groundz)
		local angleAttack = math.atan2(br.r_closestEnemy._groundx - self._groundx, br.r_closestEnemy._groundz - self._groundz)
		local aDist = AngDist(self.angle, angleAttack)

		if dist <= aiParams.attackRange and math.abs(aDist) < aiParams.attackRangeAngle*math.pi/180 then

			local v = Vector:New(br.r_closestEnemy._groundx - self._groundx, 0, br.r_closestEnemy._groundz - self._groundz)
			v:Normalize()
			v.X = v.X * FRand(0.9, 1.1)
			v.Y = FRand(0.9, 1.1)
			v.Z = v.Z * FRand(0.9, 1.1)

			ENTITY.PO_SetPlayerFlying(br.r_closestEnemy._Entity, 0.3)
			ENTITY.SetVelocity(br.r_closestEnemy._Entity, v.X*par3, v.Y*par4, v.Z*par3)

			local cam = aiParams.ShieldBlow
			Game._EarthQuakeProc:Add(br.r_closestEnemy._groundx, br.r_closestEnemy._groundy, br.r_closestEnemy._groundz, cam.cameraShakeTime, self.StompRange, cam.cameraShake * 0.1, cam.cameraShake)
			local x,y,z = CAM.GetAng()
			x = x - cam.cameraMess.X * FRand(0.9, 1.1)
			y = y - cam.cameraMess.Y * FRand(0.9, 1.1)
			z = z - cam.cameraMess.Z * FRand(0.9, 1.1)
			CAM.SetAng(x,y,z)

            self:PlayRandomSound2D("shieldhit")
		end
	end
end

function o:CustomOnDamage(he,x,y,z,obj, damage, type)
    if type == AttackTypes.Demon then
        return false
    end

    if he then
        local t,e,j = PHYSICS.GetHavokBodyInfo(he)
        local jName = MDL.GetJointName(e,j)
        if jName == "LeftForeArm" or jName == "LeftShield" or jName == "LeftHand" or jName == "RightHand" then
            if type == AttackTypes.Shotgun or type == AttackTypes.MiniGun or type == AttackTypes.Painkiller or type == AttackTypes.Stake then
				self:PlaySound({"$/actor/maso/maso_hit_impact1","$/actor/maso/maso_hit_impact2"},22,52)
            end
			return true
		end
	else
		if type == AttackTypes.Physics then
			return false
		end
		if x and type == AttackTypes.Rocket then
			local x1,y1,z1 = self:GetJointPos("root")
			local dist = Dist3D(x,y,z,x1,y1,z1)
			Game:Print("odleglosc wybuchu od jointa : "..dist.." "..damage)
			if dist < 1.5 then
				damage = damage * (15/10 - dist)*10/15
				return false, damage
			end
		end
	end
	return false
end

Valkyra._CustomAiStates = {

shieldAttack = {
	_lastTimeAttack = 0,
	name = "shieldAttack",
	attackAnimation = "atak3",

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
		if self._lastTimeAttack + 0.3 < brain._currentTime and brain._distToNearestEnemy < actor.AiParams.attackRange / 1.5 and brain._seeEnemy then
			if actor.Animation == self.attackAnimation then
				return 0.0
			end
			return 0.8
		end
		return 0.0
	end
}

}
