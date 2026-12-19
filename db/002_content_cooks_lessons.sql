-- Delete the old 2b tables if you made them (they're empty, so nothing is lost)
drop table if exists method_steps, version_steps, version_ingredients, ingredients;

-- Give each version its ingredient list, an empty list by default
-- Shape: [{"name": "flour", "qty": 250, "unit": "g"}]
alter table recipe_versions add column ingredients jsonb not null default '[]';
-- Give each version its method steps, an empty list by default
-- Shape: ["Whisk flour and eggs", "Rest the batter 2 hours"]
alter table recipe_versions add column steps jsonb not null default '[]';

-- Make the table that logs each time you cook a version
create table cooks (
  -- Unique id, generated automatically
  id uuid primary key default gen_random_uuid(),
  -- The version you cooked; deleting the version deletes its cooks
  version_id uuid not null references recipe_versions(id) on delete cascade,
  -- The day you cooked it, today by default
  cooked_on date not null default current_date,
  -- How it went
  notes text,
  -- When the row was saved
  created_at timestamptz not null default now()
);

-- Make the table of lessons you learn while cooking
create table lessons (
  -- Unique id, generated automatically
  id uuid primary key default gen_random_uuid(),
  -- The recipe the lesson is about; deleting the recipe deletes its lessons
  recipe_id uuid not null references recipes(id) on delete cascade,
  -- The lesson itself, like "rest the batter 2 hours"
  body text not null,
  -- The cook it came from, if any; the lesson stays if that cook is deleted
  from_cook_id uuid references cooks(id) on delete set null,
  -- The version that put it into practice; empty means not tried yet
  applied_in_version_id uuid references recipe_versions(id) on delete set null,
  -- When the lesson was saved
  created_at timestamptz not null default now()
);
