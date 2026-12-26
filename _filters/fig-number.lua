-- 그림 번호에 장 번호를 붙인다: "그림 1" → "그림 3.1"
function Pandoc(doc)
  if not doc.meta.chapter then return nil end
  local ch = pandoc.utils.stringify(doc.meta.chapter)
  return doc:walk({
    Inlines = function(xs)
      for i, x in ipairs(xs) do
        if x.t == "Str" and x.text:match("^그림") then
          for j = i, math.min(i + 2, #xs) do
            if xs[j].t == "Str" and xs[j].text:match("%d+") and not xs[j].text:match("%.") then
              xs[j].text = xs[j].text:gsub("(%d+)", ch .. ".%1", 1)
              return xs
            end
          end
        end
      end
    end,
  })
end
