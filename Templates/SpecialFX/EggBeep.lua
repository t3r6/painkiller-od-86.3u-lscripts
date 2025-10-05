function o:OnCreateEntity()
	self:PO_Create(BodyTypes.FromMesh,nil,ECollisionGroups.Missile)
	self:Client_OnCreateEntity(self._Entity)
end

function o:Client_OnCreateEntity(entity)
	ENTITY.EnableDraw(entity, false)
end

function o:Tick(delta)
	if not self.StickyEgg or not self.StickyEgg._Entity then
		GObjects:ToKill(self)
	end
end

function o:OnDamage( damage, owner, attacktype, x, y, z, nx, ny, nz, he )
	if self.StickyEgg then
		self.StickyEgg._dieaftertime = true
		self.StickyEgg._time = 2
	end
end