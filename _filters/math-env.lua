-- 정의·정리·증명 상자와 계층 번호.
-- 1층(장.번호):       정의, 정리, 명제
-- 2층(장.번호.번호):  보조정리, 따름정리, 예  (바로 앞의 1층 항목에 딸린다)
local KIND = {
  def = { "정의", 1 }, thm = { "정리", 1 }, prp = { "명제", 1 },
  lem = { "보조정리", 2 }, cor = { "따름정리", 2 }, exm = { "예", 2 },
}

local STATUS = { standard = "표준 결과", lean = "Lean 확인", claim = "원고의 주장" }

local function kind_of(id)
  local k, name = id:match("^(%a+)%-(.+)$")
  if k and KIND[k] then return k, name end
end

local function raw(s) return pandoc.RawBlock("html", s) end

function Pandoc(doc)
  if not doc.meta.chapter then return nil end
  local chapter = pandoc.utils.stringify(doc.meta.chapter)
  local n, sub, exercise = 0, 0, 0
  local refs = {}

  local function fold(div, mark)
    local note = div.attributes.note
    local out = pandoc.List({ raw('<details class="' .. (mark == "증명" and "proof" or "solution") ..
      '"><summary>[' .. mark .. "]" ..
      (note and ' <span class="fold-note">' .. note .. "</span>" or "") ..
      '</summary><div class="fold-body">') })
    out:extend(div.content)
    out:insert(raw("</div></details>"))
    return out
  end

  -- 선행지식 블록: 제목은 첫 번째 머리글에서 가져온다
  local function prereq(div)
    local title, body = "", div.content
    if body[1] and body[1].t == "Header" then
      title = pandoc.utils.stringify(body[1].content)
      body:remove(1)
    end
    local out = pandoc.List({ raw('<details class="prereq"><summary><span class="prereq-mark">선행지식</span> ' ..
      title .. '</summary><div class="fold-body">') })
    out:extend(body)
    out:insert(raw("</div></details>"))
    return out
  end

  local function env(div)
    if div.classes:includes("prereq") then return prereq(div) end
    if div.classes:includes("proof") then return fold(div, "증명") end
    if div.classes:includes("solution") then return fold(div, "풀이") end
    if div.classes:includes("exercise") then
      exercise = exercise + 1
      div.content:insert(1, pandoc.Para({ pandoc.Span("문제 " .. exercise, { class = "env-label" }) }))
      return div
    end
    local k, name = kind_of(div.identifier)
    if not k then return nil end
    local number
    if KIND[k][2] == 1 then
      n, sub = n + 1, 0
      number = chapter .. "." .. n
    else
      assert(n > 0, "딸릴 항목이 없습니다: " .. div.identifier)
      sub = sub + 1
      number = chapter .. "." .. n .. "." .. sub
    end
    local label = KIND[k][1] .. " " .. number
    local id = name .. "-" .. k
    refs[div.identifier] = { label = label, id = id }
    local head = pandoc.List({ pandoc.Span(label, { class = "env-label" }) })
    local body = div.content
    if body[1] and body[1].t == "Header" then
      head:extend({ pandoc.Space(), pandoc.Span(body[1].content, { class = "env-title" }) })
      body:remove(1)
    end
    local st = div.attributes.status
    if st then
      head:insert(pandoc.Span(assert(STATUS[st], "알 수 없는 상태: " .. st), { class = "status status-" .. st }))
    end
    body:insert(1, pandoc.Div(pandoc.Para(head), { class = "env-head" }))
    return pandoc.Div(body, pandoc.Attr(id, { "env", "env-" .. k }))
  end

  doc.blocks = doc.blocks:walk({ traverse = "topdown", Div = env })
  doc.blocks = doc.blocks:walk({
    Cite = function(c)
      local r = refs[c.citations[1].id]
      if r then return pandoc.Link(r.label, "#" .. r.id, "", { class = "env-ref" }) end
    end,
  })
  return doc
end
