BEGIN;
CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
DECLARE
    tbl RECORD;
BEGIN
    FOR tbl IN
        SELECT c.table_name
        FROM information_schema.columns c

        JOIN information_schema.tables t
        ON c.table_schema = t.table_schema
        AND c.table_name = t.table_name

        WHERE c.table_schema = 'public'
        AND c.column_name = 'updated_at'
        AND t.table_type = 'BASE TABLE'

    LOOP

        EXECUTE FORMAT(
            'DROP TRIGGER IF EXISTS trg_updated_at
             ON public.%I',
            tbl.table_name
        );

        EXECUTE FORMAT(
            'CREATE TRIGGER trg_updated_at
             BEFORE UPDATE ON public.%I
             FOR EACH ROW
             EXECUTE FUNCTION update_timestamp()',
            tbl.table_name
        );

    END LOOP;
END;
$$;
COMMIT;
