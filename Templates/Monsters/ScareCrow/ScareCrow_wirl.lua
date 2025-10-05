function ScareCrow_wirl:OnInitTemplate()
    self:SetAIBrain()
    self.angler = 0
	self._AIBrain._lastTornadoDamage = {}
	if not Lev.whirlnum then Lev.whirlnum = 0 end
end

function ScareCrow_wirl:OnCreateEntity()
	ENTITY.EnableDemonic(self._Entity,true,true)
	self._sfx = self:BindSound("actor/mw_scarecrow/wirl_loop",10,50,true)
	Lev.whirlnum = Lev.whirlnum + 1
end

function o:CustomUpdate()
	local l_joint=  MDL.GetJointIndex(self._Entity, "l_arm")
	local r_joint=  MDL.GetJointIndex(self._Entity, "r_arm")
	local t_joint=  MDL.GetJointIndex(self._Entity, "toe")
	local px,py,pz = MDL.GetJointPos(self._Entity,l_joint)
	local lx,ly,lz = MDL.GetJointPos(self._Entity,r_joint)
	local tx,ty,tz = MDL.GetJointPos(self._Entity,t_joint)
	local side2 = Vector:New(lx-px,ly,lz-pz)
	side2:Normalize()
	AddPFX('whirlwind',0.7,Vector:New(tx+math.sin(self.angler),ty,tz+math.cos(self.angler)))
	AddPFX('whirlwind',0.7,Vector:New(tx+math.sin(self.angler+30),ty,tz+math.cos(self.angler+30)))
	AddPFX('whirlwind',0.7,Vector:New(tx+math.sin(self.angler+30),ty+1,tz+math.cos(self.angler+30)))
	AddPFX('whirlwind',0.7,Vector:New(tx+math.sin(self.angler+60),ty,tz+math.cos(self.angler+60)))
	AddPFX('whirlwind',0.7,Vector:New(tx+math.sin(self.angler+60),ty+2,tz+math.cos(self.angler+60)))
	AddPFX('whirlwind02',1,Vector:New(tx+math.sin(self.angler+90),ty+4,tz+math.cos(self.angler+90)))
	self.angler=self.angler+90

	--check damage
	local items = GObjects.ClassLists.CItem.Elements
	local count = GObjects.ClassLists.CItem.Count
	for i=count,1,-1 do
		local obj = items[i]
		if Dist3D(self._groundx, self._groundy, self._groundz, obj.Pos.X, obj.Pos.Y, obj.Pos.Z) < 2 and obj.OnDamage then
			if not self._AIBrain._lastTornadoDamage[obj] or self._AIBrain._lastTornadoDamage[obj] < self._AIBrain._currentTime then
				obj:OnDamage(self.Damage, self.ObjOwner)
				self._AIBrain._lastTornadoDamage[obj] = self._AIBrain._currentTime + 0.2
			end
		end
	end

	for i,obj in Game.Players do
		if Dist3D(self._groundx, self._groundy, self._groundz, obj._groundx, obj._groundy, obj._groundz) < 2 then
			if not self._AIBrain._lastTornadoDamage[obj] or self._AIBrain._lastTornadoDamage[obj] < self._AIBrain._currentTime then
				obj:OnDamage(self.Damage, self)
				self._AIBrain._lastTornadoDamage[obj] = self._AIBrain._currentTime + 0.2
			end
		end
	end

	local actors = Actors.AliveList.Elements
	local actorsCount = Actors.AliveList.Count
	for i=actorsCount,1,-1 do
		local obj = actors[i]
		if Dist3D(self._groundx, self._groundy, self._groundz, obj._groundx, obj._groundy, obj._groundz) < 2 then
			if obj ~= self.ObjOwner and obj ~= self then
				if not self._AIBrain._lastTornadoDamage[obj] or self._AIBrain._lastTornadoDamage[obj] < self._AIBrain._currentTime then
					obj:OnDamage(self.Damage, self)
					self._AIBrain._lastTornadoDamage[obj] = self._AIBrain._currentTime + 0.2
				end
			end
		end
	end
end

function o:CustomOnDeath()
	if self._sfx then
		self:PlaySound({"$/actor/mw_scarecrow/wirl_out"})
		ENTITY.Release(self._sfx)
		self._sfx = nil
	end
end

function o:CustomDelete()
	Lev.whirlnum=Lev.whirlnum -1
end

function o:OnTick(delta)
	self.Timer = self.Timer - delta
	if self.Timer < 0 then GObjects:ToKill(self) end
end
