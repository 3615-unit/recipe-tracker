-- Make the table that holds one row per dish
create table recipes (
  -- Unique id for each recipe, generated automatically
  id uuid primary key default gen_random_uuid(),
  -- Dish name, required
  title text not null,
  -- Where it came from (YouTube or a website), empty if it's your own
  source_url text,
  -- Link to the photo at the top of the page
  hero_image text,
  -- The version you cook now (linked at the bottom, once versions exist)
  current_version_id uuid,
  -- When the row was created, set automatically
  created_at timestamptz not null default now()
);

-- Make the table that holds every version of every recipe
create table recipe_versions (
  -- Unique id for this version
  id uuid primary key default gen_random_uuid(),
  -- The recipe it belongs to; deleting the recipe deletes its versions
  recipe_id uuid not null references recipes(id) on delete cascade,
  -- 1, 2, 3 and so on, counted for each recipe
  version_number int not null,
  -- The version this one was edited from, empty for version 1
  parent_version_id uuid references recipe_versions(id),
  -- Short note on what changed, like "less sugar"
  change_note text,
  -- How it was made: typed by hand, from a screenshot or from YouTube
  source text not null default 'manual' check (source in ('manual', 'screenshot', 'youtube')),
  -- How many people this version serves
  servings int,
  -- When this version was saved
  created_at timestamptz not null default now(),
  -- Stops one recipe from having two "version 2"s
  unique (recipe_id, version_number)
);

-- Now that versions exist, link recipes to their current version
alter table recipes
  -- Name the rule so error messages are easy to read
  add constraint recipes_current_version_fk
  -- The value must be a real version id; if that version is deleted, clear it
  foreign key (current_version_id) references recipe_versions(id) on delete set null;
