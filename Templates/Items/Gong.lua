--o.OnInitTemplate = CItem.StdOnInitTemplate

function o:OnCreateEntity()
	self:PO_Create(BodyTypes.FromMesh)
    ENTITY.PO_SetMovedByExplosions(self._Entity, false)

--    MDL.SetAnim(self._Entity,"none")
end

function o:CustomOnDamage(damage, owner, attacktype, x, y, z, nx, ny, nz, he)
	 if he then
        local t,e,j = PHYSICS.GetHavokBodyInfo(he)
        local jName = MDL.GetJointName(e,j)
        if jName == "gong" and attacktype ~= AttackTypes.FlameThrower then
			PlaySound3D("impacts/gong"..math.random(2),self.Pos.X,self.Pos.Y,self.Pos.Z,36,52)
		end
	else
		if x and IsExplosiveAttack[attacktype] then
			local d = Dist3D(self.Pos.X,self.Pos.Y,self.Pos.Z, x, y, z) * 20
			if d < (math.random(80)+40) then
				PlaySound3D("impacts/gong"..math.random(2),self.Pos.X,self.Pos.Y,self.Pos.Z,16/(d*0.01+0.4),52)
			end
		end
	end
end
