-- name: get-subscriber-tags
-- Aggregates subscriber tags (the attribs.tags JSON array) into distinct tags with
-- the number of subscribers carrying each, most frequent first.
-- The CASE guards the ARGUMENT to jsonb_array_elements_text() so the function only ever
-- receives an array. jsonb_array_elements_text() raises "cannot extract elements from a
-- scalar" on a non-array `tags` value; a WHERE jsonb_typeof(...) = 'array' guard only
-- prevents that when the planner happens to filter before evaluating the set-returning
-- function, which is not guaranteed across query plans / PG versions. Guarding the
-- argument is planner-independent: non-array / null / absent values collapse to an empty
-- array and simply contribute no rows.
SELECT tag, COUNT(*) AS count
    FROM subscribers,
        jsonb_array_elements_text(
            CASE WHEN jsonb_typeof(attribs->'tags') = 'array' THEN attribs->'tags' ELSE '[]'::JSONB END
        ) AS tag
    GROUP BY tag
    ORDER BY count DESC, tag ASC;
