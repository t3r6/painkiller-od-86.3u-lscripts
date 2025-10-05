o.OnInitTemplate = CItem.StdOnInitTemplate

function o:OnCreateEntity()
	self:PO_Create(BodyTypes.FromMesh)
end

function o:CustomOnDeath(x,y,z)
	if not x or not y or not z then
		x = self.Pos.X
		y = self.Pos.Y
		z = self.Pos.Z
	end

	if Player then
		for i,o in Game.Players do
			if not o._died and o.Health > 0 then
				local a,b,c = ENTITY.GetPosition(o._Entity)
					local dist = Dist3D(x,y,z,a,b,c)
					if dist < self.Poison.Range then
		  			o._poisoned = self.Poison.TimeOut
					o._poisonedTime = 0
					o._poison = self.Poison
					if not Lev.r_procPoison then
						Lev.r_procPoison = GObjects:Add(TempObjName(),CloneTemplate("PPoison.CProcess"))
					end
					Lev.r_procPoison.ColorOfQuad = Color:New(255, 10, 10)
					Lev.r_procPoison.QuadAlphaMax = 50
				end
			end
		end
	end
	local actorsElements = Actors.Elements
	local actorsCount = Actors.Count
	for i=1,actorsCount do
		local v = actorsElements[i]
		if not v._died and v.Health > 0 then
			local a,b,c = ENTITY.GetWorldPosition(v._Entity)
			local dist = Dist3D(x,y,z,a,b,c)
			if dist < self.Poison.Range then
				v.SlowMod=0.1
				v:SlowObject2(v,0.1)
				v:Update()
			end
		end
	end

end
