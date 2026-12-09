-- Notebook viewers (Jupyter, VS Code) can't show embedded images inside HTML
-- tags, and Pandoc writes side-by-side layouts and captioned figures to a
-- notebook as HTML. For non-HTML formats, write each figure as a plain
-- Markdown image followed by its caption instead. HTML output is unchanged.

function Figure(fig)
  if quarto.doc.is_format("html") then return nil end
  local blocks = pandoc.List()
  fig.content:walk({
    Image = function(img)
      img.caption = {}
      img.attributes = {}  -- a width would also make Pandoc write an HTML tag
      blocks:insert(pandoc.Para({ img }))
    end
  })
  for _, b in ipairs(fig.caption.long) do
    blocks:insert(pandoc.Para(b.content))
  end
  return blocks
end

function Div(el)
  if not quarto.doc.is_format("html") and el.attributes["layout-ncol"] then
    return el.content
  end
end
