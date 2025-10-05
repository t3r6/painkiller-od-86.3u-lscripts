function Loki_Small:OnPrecache()
	Cache:PrecacheActor("Loki_Small_v2.CActor")
	Cache:PrecacheActor("Loki_Small_v3.CActor")
	Cache:PrecacheSounds("actor/loki_small/tick_big_explode")
end

function Loki_Small:OnInitTemplate()
	self._LokiStage = 1
	self._toNextTransform = 0
end

function Loki_Small:OnUnbind()
	self.Pos.X,self.Pos.Y,self.Pos.Z = ENTITY.GetPosition(self._Entity)
	self.CreatePO = true
	self:SetAIBrain()
	self:Apply()

	--local v = Vector:New(x - self.ObjOwner.Pos.X, y - self.ObjOwner.Pos.Y, z - self.ObjOwner.Pos.Z)
	--v.Y = math.abs(v.Y)
	--v.X = v.X * force
	--v.Z = v.Z * force

	local v = self._addVel
	v:Normalize()

	self.angle = math.atan2(v.X, v.Z)
	self._angleDest = self.angle

	self.AIenabled = false
	self.enableAIin = 20
	local force = self.breedJumpVelocity
	ENTITY.PO_SetFlying(self._Entity, true)
	self:PlaySound("born")
	ENTITY.SetVelocity(self._Entity, v.X*force*0.5,v.Y*force,v.Z*force*0.5)

	self:SetAnim("walk", true)
	self.AiParams.timeToTransform = FRand(self.AiParams.timeToTransform * 0.9, self.AiParams.timeToTransform * 1.1)
end

function Loki_Small:CustomUpdate()
	if not ENTITY.PO_Exist(self._Entity) then
		return
	end
	self._toNextTransform = self._toNextTransform + 1
	if self._toNextTransform > self.AiParams.timeToTransform then
		self._toNextTransform = 0
		self._LokiStage	= self._LokiStage + 1

		ENTITY.PO_Enable(self._Entity, false)

		self._disableDeathSounds = true
		self:PlaySound("tick_morph_into_bigger")

		local t
		if self._LokiStage == 3 then
			t = CloneTemplate("Loki_Small_v3.CActor")
		else
			t = CloneTemplate("Loki_Small_v2.CActor")
		end
		t._LokiStage = self._LokiStage

		local obj = GObjects:Add(TempObjName(), t)
		obj.Pos.X = self.Pos.X
		obj.Pos.Y = self.Pos.Y
		obj.Pos.Z = self.Pos.Z
		obj.angle = self.angle
		obj._angleDest = self._angleDest
		obj:SetAIBrain()
		obj:Apply()
		obj:SetAnim("walk", true)
		obj:Synchronize()

		local tdj = obj.s_SubClass.DeathJoints
		if tdj then
			local size = obj._SphereSize * 0.4
			for i=1,table.getn(tdj) do
				--local x,y,z = obj:GetJointPos(tdj[i])
				--AddPFX(self.transformIntoBigVampFX, size ,Vector:New(x,y,z))
				obj:BindFX(self.transformFX, size, tdj[i])
			end
		end
		--Game.BodyCountTotal = Game.BodyCountTotal - 1
		GObjects:ToKill(self)
	end

	if math.random(1000) < 25 then
		if self._AIBrain then
			local enemy = self._AIBrain.r_closestEnemy
			if enemy then
				self:Stop()
				self:RotateToVector(enemy._groundx,enemy._groundy,enemy._groundz)
			end
		end
	end
end

-------------------------------

function Loki_Small:SetIdle()
	--if debugMarek then Game:Print(self._Name.." loki small wants idle") end
end
