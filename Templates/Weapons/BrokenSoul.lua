-------------------------------------------------------------------------------
function BrokenSoul:OnCreateEntity()
	if self.Central == 1 then
		ENTITY.EnableNetworkSynchronization(self._Entity,true,false,2)
		ENTITY.SetSynchroString(self._Entity,"BrokenSoul.CItem")
	end
    self:PO_Create(BodyTypes.SphereSweep,0.001,ECollisionGroups.Noncolliding)
    ENTITY.EnableDraw(self._Entity,false)
    ENTITY.EnableCollisions(self._Entity)
    ENTITY.PO_SetMovedByExplosions(self._Entity, false)
    self._time = 0
    self._lPos = Vector:New(self.Pos)

	if self.Central == 1 then
		self:Client_OnCreateEntity(self._Entity)
	end
	ENTITY.PO_SetMissile(self._Entity)
end
--============================================================================
function BrokenSoul:Client_OnCreateEntity(entity)
	local fx = AddPFX("FX_scream",0.5)
	ENTITY.RegisterChild(entity,fx)

	local fx = AddPFX("FX_scream2",0.55)
	ENTITY.RegisterChild(entity,fx)
end
--============================================================================
function BrokenSoul:OnPrecache()
	Cache:PrecacheParticleFX("FX_scream")
	Cache:PrecacheParticleFX("FX_scream2")
end
-------------------------------------------------------------------------------
function BrokenSoul:Update()
    self.Timeout = self.Timeout - 1
    if self.Timeout <= 0 then
        self:OnCollision(self.Pos.X,self.Pos.Y,self.Pos.Z,0,0,0)
    end
end
-------------------------------------------------------------------------------
function BrokenSoul:Tick(delta)
    self._time = self._time + delta
    local x,y,z = ENTITY.GetPosition(self._Entity)
    local vx,vy,vz,vl = ENTITY.GetVelocity(self._Entity)

    ENTITY.RemoveFromIntersectionSolver(self.ObjOwner._Entity)
    ENTITY.RemoveFromIntersectionSolver(self._Entity)
    local b,d,lx,ly,lz,nx,ny,nz,he,e = WORLD.LineTrace(self._lPos.X,self._lPos.Y,self._lPos.Z,x,y,z)
    ENTITY.AddToIntersectionSolver(self.ObjOwner._Entity)
    ENTITY.AddToIntersectionSolver(self._Entity)

    if b then self:OnCollision(lx,ly,lz,nx,ny,nz,e,he) end
    self._lPos:Set(x,y,z)
	if self._time > self.Timeout then
	    GObjects:ToKill(self)
	end
end
-------------------------------------------------------------------------------
function BrokenSoul:OnCollision(x,y,z,nx,ny,nz,e,he)
    local obj = EntityToObject[e]
    if obj then
	    d=self.damage
	    if obj.OnDamage then
			if obj.ToughOne or obj.IsBoss then
    			self.CL_OnHit(x,y,z)
	    		GObjects:ToKill(self)
				local o
				if not obj.ScreamDamage then o=100 else o=obj.ScreamDamage end
				if math.random(100)>o then d=0 end
			end
            obj:OnDamage(d,self.ObjOwner,AttackTypes.Scream,x,y,z,nx,ny,nz,he)
        end
		return
    end
	self.CL_OnHit(x,y,z)
	if ENTITY.IsFixedMesh(e) then
		GObjects:ToKill(self)
	end
end
-------------------------------------------------------------------------------
function BrokenSoul:CL_OnHit(x,y,z)
    PlaySound3D("impacts/bullet-glass1",x,y,z,10,25)
end
Network:RegisterMethod("BrokenSoul.CL_OnHit", NCallOn.AllClients, NMode.Unreliable, "fff")
-------------------------------------------------------------------------------
