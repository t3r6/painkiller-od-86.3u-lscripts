function o:OnCreateEntity()
	self:PO_Create(BodyTypes.FromMesh,nil,ECollisionGroups.Noncolliding)
end

function o:Update()
	if self._throwed then
		self._throwed = self._throwed - 1
		if self._throwed < 0 then
			MDL.SetRagdollCollisionGroup(self._Entity, ECollisionGroups.RagdollNonColliding)
			self:BindSound("actor/vamp/vamp_stone-swish",4,28,false)
			self._throwed = nil
		end
	end

	if math.random(100) < 3 then
		local idx  = MDL.GetJointIndex(self._Entity, "root")
		local x,y,z = MDL.GetJointPos(self._Entity, idx)
		local ke = AddItem(self.fx,0.3,Vector:New(x,y,z),true)
		--ENTITY.PO_SetCollisionGroup(ke, ECollisionGroups.InsideItems)
	end

	if self.TimeToLive then
		if self.TimeToLive > 0 then
			self.TimeToLive = self.TimeToLive - 1
		else
			GObjects:ToKill(self)
			--Game:Print("not pinned...kill")
		end
	end
end
