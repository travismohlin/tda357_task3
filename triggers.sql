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

        ELSEIF EXISTS(SELECT 1 FROM WaitingList WHERE student = NEW.student AND course = NEW.course) THEN
            RAISE EXCEPTION 'Already in waitinglist';

        ELSEIF EXISTS(SELECT 1 FROM warnOverfull WHERE course = NEW.course) THEN --checks i course in warnOverfull.
            INSERT INTO WaitingList (student, course, position) 
            SELECT NEW.student, NEW.course, COALESCE(MAX(position),0)+1 -- Gets position for course and adds with one, the other values are NEW inputs
            FROM WaitingList WHERE course = NEW.course;
            RAISE NOTICE 'Course is full';
        ELSE 
            INSERT INTO registered (student, course) VALUES (NEW.student, NEW.course);
                                                                                              --Makes sure that the position is set to one after the greatest already there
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


    --WaitingList should remove and move all other one step
    IF WaitingList
    -- IF unregistered it has to update other tables

    --Registered should remove student from that course
    IF EXISTS(SELECT 1 FROM Registered WHERE student = OLD.student) THEN
        DELETE student;
        
    RETURN OLD;
    END;
    $unregister_stamp$ LANGUAGE plpgsql;


CREATE TRIGGER unregister
    INSTEAD OF DELETE ON Registrations -- Since a view and not table
    FOR EACH ROW
    EXECUTE FUNCTION unregister();