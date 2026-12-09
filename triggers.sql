--TRIGGERS--

CREATE FUNCTION register() RETURNS TRIGGER AS $register_stamp$
    BEGIN
        --Gives True if return 1, else raise exeption.
        --Checks if new inserted already in table and then returns what in select if found. As long as return-> true
        IF EXISTS(SELECT 1 FROM Registered WHERE student = NEW.student AND course = NEW.course) THEN 
            RAISE EXCEPTION 'Already registered';     
            
        ELSEIF EXISTS(SELECT 1 FROM Prerequisites r WHERE r.course = NEW.course AND NOT EXISTS 
                    (SELECT 1 FROM PassedCourses p WHERE p.student = NEW.student AND p.course = r.requires)) THEN -- Need to implement requires as a view
                    RAISE EXCEPTION 'EJ behörig';   
        
        ELSEIF EXISTS(SELECT 1 FROM PassedCourses WHERE student = NEW.student AND course = NEW.course) THEN
            RAISE EXCEPTION 'Already passed';

        ELSEIF EXISTS(SELECT 1 FROM waitinglist WHERE student = NEW.student AND course = NEW.course) THEN
            RAISE EXCEPTION 'Already in waitinglist';

        ELSEIF EXISTS(SELECT 1 FROM warnOverfull WHERE course = NEW.course) THEN --checks i course in warnOverfull.
            INSERT INTO waitinglist (student, course) VALUES (NEW.student, NEW.course); -- inserts student to waitinglist if course full
            RAISE NOTICE 'Course is full';
        END IF;
     RETURN NEW;
    END;
    $register_stamp$ LANGUAGE plpgsql;

CREATE TRIGGER register
    INSTEAD OF INSERT ON Registrations -- Since a view and not table
    FOR EACH ROW
    EXECUTE FUNCTION register();


CREATE FUNCTION unregister() RETURNS TRIGGER AS $unregister_stamp$ 
    DECLARE
    BEGIN

    IF WaitingList
    -- IF unregistered it has to update other tables

    RETURN OLD;
    END;
    $unregister_stamp$ LANGUAGE plpgsql;


CREATE TRIGGER unregister
    INSTEAD OF DELETE ON Registrations -- Since a view and not table
    FOR EACH ROW
    EXECUTE FUNCTION unregister();