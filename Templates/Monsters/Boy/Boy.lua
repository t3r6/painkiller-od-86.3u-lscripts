function o:OnPrecache()
	Cache:PrecacheParticleFX(self.transformIntoBigVampFX)
	Cache:PrecacheActor("BreakBoyTranfsormed.CActor")
end

o.OnInitTemplate = o.StdOnInitTemplate

function o:CustomOnDeath()
	if self.enableTransformHP and self.enableTransformHP <= self.Health then
		if self._AIBrain._onFloor then
			self:PlaySound("transform")
			self:SetAnim("idle", nil, nil, 0)
			self.throwHeart = false
			ENTITY.PO_Enable(self._Entity, false)

			local obj = GObjects:Add(TempObjName(),CloneTemplate("BreakBoyTranfsormed.CActor"))
			obj.Pos.X = self.Pos.X
			obj.Pos.Y = self.Pos.Y
			obj.Pos.Z = self.Pos.Z
			obj.angle = self.angle
			obj._angleDest = self._angleDest
			obj:Apply()
			obj:Synchronize()

			local size = obj._SphereSize * 0.4
			local tdj = obj.s_SubClass.DeathJoints
			local n = table.getn(tdj)
			for i=1,n do
				obj:BindFX(self.transformIntoBigVampFX, size, tdj[i])
			end
			if not self.NotCountable then
				Game.BodyCountTotal = Game.BodyCountTotal - 1
			end

			for i,v in self.s_SubClass.GibEmitters do
				local gibFX = v[2]
				self:BindFX(gibFX,0.3,v[1], nil,nil,nil, v[3])
			end

			GObjects:ToKill(self)
		end
	end
end

