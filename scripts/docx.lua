-- Filtre pandoc pour l'export docx (appelé par scripts/build.sh).
--
-- Tous les exports :
--   - sans titre en métadonnées, le premier titre de niveau 1 devient le titre
--     du document (page de titre) ;
--   - un titre déjà numéroté à la main (« 1. », « 2.3 », « Chapitre 02 : »,
--     « 02 : ») n'est pas renuméroté par --number-sections ;
--   - avec --toc, le contenu commence sur une nouvelle page après le sommaire.
--
-- Export d'un chapitre (métadonnée fyc-chapitre) :
--   - le titre du README devient « Chapitre NN : … » sur la page de titre ;
--   - le reste du README (durée, séquences, objectifs, auteurs) devient la
--     « Fiche du chapitre » sous le titre ;
--   - chaque fichier (cours, fil rouge, exercices, QCM) commence sur une
--     nouvelle page.

local PAGE_BREAK = pandoc.RawBlock('openxml',
  '<w:p><w:pPr><w:spacing w:before="0" w:after="0" w:line="20" w:lineRule="exact"/></w:pPr>'
  .. '<w:r><w:br w:type="page"/></w:r></w:p>')

local function is_hand_numbered(text)
  return text:match('^%d+[%.%s:]') ~= nil
      or text:match('^%d+%.%d') ~= nil
      or text:match('^Chapitre%s+%d') ~= nil
end

function Pandoc(doc)
  local meta, blocks = doc.meta, doc.blocks
  local chapitre = meta['fyc-chapitre'] ~= nil

  -- Titre du document : le premier H1 quand le front matter n'en donne pas.
  if meta.title == nil then
    for i, b in ipairs(blocks) do
      if b.t == 'Header' and b.level == 1 then
        local title = pandoc.utils.stringify(b.content)
        if chapitre then
          title = title:gsub('^(%d+)%s*:%s*', 'Chapitre %1 : ')
        end
        meta.title = pandoc.MetaInlines(pandoc.Inlines(title))
        blocks:remove(i)
        -- Chapitre : ce qui suit le titre du README, jusqu'au H1 suivant,
        -- devient la fiche du chapitre sur la page de titre.
        if chapitre then
          local fiche = pandoc.Blocks({})
          while #blocks >= i and not (blocks[i].t == 'Header' and blocks[i].level == 1) do
            fiche:insert(blocks:remove(i))
          end
          if #fiche > 0 then
            meta.abstract = pandoc.MetaBlocks(fiche)
            meta['abstract-title'] = pandoc.MetaInlines(pandoc.Inlines('Fiche du chapitre'))
          end
        end
        break
      end
    end
  end

  local out = pandoc.Blocks({})
  if PANDOC_WRITER_OPTIONS.table_of_contents then
    out:insert(PAGE_BREAK)
  end
  local first_h1 = true
  for _, b in ipairs(blocks) do
    if b.t == 'Header' then
      if is_hand_numbered(pandoc.utils.stringify(b.content)) then
        b.classes:insert('unnumbered')
      end
      if chapitre and b.level == 1 then
        if not first_h1 then out:insert(PAGE_BREAK) end
        first_h1 = false
      end
    end
    out:insert(b)
  end
  doc.blocks = out
  doc.meta = meta
  return doc
end
