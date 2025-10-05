function FireGiant:Skycicle()
	local v = Vector:New(Player._groundx, Player._groundy + self.Icicleheight,  Player._groundz)
	local number = FRand(3,7)
	local i = 0
	while (i < number) do
		local v = Vector:New(Player._groundx+FRand(-4,4), Player._groundy + self.Icicleheight+FRand(0,8),  Player._groundz+FRand(-4,4))
		local ke,obj = AddItem("lavaRain_item.CItem",FRand(2,5),v,true)
		 obj._desiredVel = Vector:New(0, 50, 0)
		 obj.Rot:FromNormalZ(0,1,0)
 		obj:Apply()
		obj:Synchronize()
	i=i+1
	end
		local v = Vector:New(Player._groundx, Player._groundy + self.Icicleheight,  Player._groundz)
		local ke,obj = AddItem("lavaRain_item.CItem",FRand(2,5),v,true)
		 obj._desiredVel = Vector:New(0, 50, 0)
		 obj.Rot:FromNormalZ(0,1,0)
 		obj:Apply()
		obj:Synchronize()
end