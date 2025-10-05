--====================================================================
-- Array
--====================================================================
Array =
{
	Elements = {},
	Count = 0,
	_Class = "Array"
}
--====================================================================
function Array:New()
	return Clone(Array)
end

function Array:NewFrom(tbl, count)
	local array = Clone(Array)
	array.Elements = tbl
	array.Count = count or table.getn(tbl)
	return array
end
----------------------------------------------------------------------
function Array:Add(obj)
	self.Count = self.Count + 1
	self.Elements[self.Count] = obj
--	return self.Count
end
----------------------------------------------------------------------
--function Array:AddUnique(obj)
--  for i=1,self.Count do
--	  if self.Elements[i] == obj then return end
--  end
--  self.Count = self.Count + 1
--	self.Elements[self.Count] = obj
--	return self.Count
--end
----------------------------------------------------------------------
--function Array:Insert(idx,obj)
--	table.insert(self.Elements,idx,obj)
--	  self.Count = self.Count + 1
--	return idx
--end
----------------------------------------------------------------------
function Array:Clear()
	self.Elements = {}
	self.Count = 0
end
----------------------------------------------------------------------
function Array:FastClear()
	self.Count = 0
end
----------------------------------------------------------------------
function Array:FindByField(field,val)
	local c = 1
	for i,o in self.Elements do
		if rawget(o,field) == val then return c end
		c = c + 1
	end
	return -1
end
----------------------------------------------------------------------
function MyCompareFunc(e1,e2)
	if rawget(e1,Array.SortField) > rawget(e2,Array.SortField) then return true end
	return false
end
----------------------------------------------------------------------
function Array:SortByField(field)
	Array.SortField = field
	table.sort(self.Elements,MyCompareFunc)
end
----------------------------------------------------------------------
function Array:ExecFunction(func,...)
	for i=1,self.Count do
		func(self.Elements[i],arg)
	end
end
--====================================================================
--function Array:RemoveByIndex(idx)
--	if idx>-1 then
--		table.remove(self.Elements,idx)
--		self.Count = self.Count - 1
--	end
--end
--====================================================================
function Array:IndexOf(obj)
	for i=self.Count,1,-1 do
		if self.Elements[i] == obj then return i end
	end
	return nil
end
--====================================================================
function Array:Remove(obj)
	for i=self.Count,1,-1 do
		if self.Elements[i] == obj then
			for j=i+1,self.Count do
				self.Elements[j-1] = self.Elements[j]
			end
			self.Elements[self.Count] = nil
			self.Count = self.Count - 1
			return
		end
	end
end

function Array:FastRemove(obj)
	for i=self.Count,1,-1 do
		if self.Elements[i] == obj then
			self.Elements[i] = self.Elements[self.Count]
			self.Elements[self.Count] = nil
			self.Count = self.Count - 1
			return
		end
	end
end
----------------------------------------------------------------------
function Array:GetElementsWithFieldValue(field,value)
	local array = {}
	local cnt = 0
	local i, v = next(self.Elements, nil)
	if type(value) == "string" then
		local l = string.find(value,"*")
		l = l - 1
		if l < 0 then l = string.len(value) end
		while i do
			if v[field] and string.sub(v[field],1,l) == string.sub(value,1,l) then
				cnt = cnt+1
				array[cnt] = v
			end
			i, v = next(self.Elements, i)
		end
	else
		while i do
			if v[field] and v[field]==value then
				cnt = cnt+1
				array[cnt] = v
			end
			i, v = next(self.Elements, i)
		end
	end
	return array,cnt
end
--====================================================================
function Array:SaveString(x,y,z)
	if self.Count < 1 then
		return "Array:New()"
	end
	local str = "Array:NewFrom({"
	for i=1,self.Count do
		local v = self.Elements[i]
		if type(v) ~= "table" then
			str = str..v..','
		else
			if IsObjRef(v) then
				str = str..'"ref:'..v._Name..'",'
			else
				str = str..SaveFullTableRecursive(v)..','
			end
		end
	end
	str = string.sub(str,1,-2)
	str = str.."},"..self.Count..")"
	return str
end
--====================================================================
function Array:IsDefault()
	if self.Count ~= 0 then return false end
	return true
end
--====================================================================
function AddObjToTable(tbl,obj)
	for i,v in tbl do
		if v == obj then return obj end
	end
	table.insert(tbl,obj)
end
--============================================================================
function RemoveObjFromTable(tbl,obj)
	for i,v in tbl do
		if v == obj then
			table.remove(tbl,i)
			return
		end
	end
end
--============================================================================

FastArray =
{
	IndexTable = {},
	_Class = "FastArray"
}
Inherit(FastArray,Array)

function FastArray:New()
	return Clone(FastArray)
end

function FastArray:NewFrom(tbl, count)
	local array = Clone(FastArray)
	array.Elements = tbl
	array.Count = count or table.getn(tbl)
	for i=1,array.Count do
		self.IndexTable[array.Elements[i]] = i
	end
	return array
end

function FastArray:Add(obj)
	self.Count = self.Count + 1
	self.Elements[self.Count] = obj
	self.IndexTable[obj] = self.Count
end

function FastArray:Clear()
	self.Elements = {}
	self.Count = 0
	self.IndexTable = {}
end

function FastArray:FastClear()
	self.Count = 0
	self.IndexTable = {}
end

function FastArray:IndexOf(obj)
	return self.IndexTable[obj]
end

function FastArray:Remove(obj)
	if not self.IndexTable[obj] then return end
	local i = self.IndexTable[obj]
	for j=i+1,self.Count do
		local next = self.Elements[j]
		self.IndexTable[next] = j-1
		self.Elements[j-1] = next
	end
	self.Elements[self.Count] = nil
	self.IndexTable[obj] = nil
	self.Count = self.Count - 1
end

function FastArray:FastRemove(obj)
	if not self.IndexTable[obj] then return end
	local i = self.IndexTable[obj]
	local last = self.Elements[self.Count]
	self.IndexTable[last] = i
	self.Elements[i] = last
	self.Elements[self.Count] = nil
	self.IndexTable[obj] = nil
	self.Count = self.Count - 1
end

function FastArray:SaveString(x,y,z)
	if self.Count < 1 then
		return "FastArray:New()"
	end
	local str = "FastArray:NewFrom({"
	for i=1,self.Count do
		local v = self.Elements[i]
		if type(v) ~= "table" then
			str = str..v..','
		else
			if IsObjRef(v) then
				str = str..'"ref:'..v._Name..'",'
			else
				str = str..SaveFullTableRecursive(v)..','
			end
		end
	end
	str = string.sub(str,1,-2)
	str = str.."},"..self.Count..")"
	return str
end