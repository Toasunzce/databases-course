-- 1. Triggers (w/funcs)

--   WorkOrder cost updates

CREATE OR REPLACE FUNCTION fn_recalc_total_cost()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE WorkOrders wo
    SET total_cost = COALESCE(SELECT SUM(wop.quantity * wop.price_at_order)
                              FROM WorkOrderParts wop
                              WHERE wop.work_order_id = wo.id, 0)
                   + COALESCE(SELECT wos.quantity * wos.price_at_order
                              FROM WorkOrderServices wos
                              WHERE wos.work_order_id = wo.id, 0)
    WHERE wo.id = COALESCE(NEW.work_order_id, OLD.work_order_id);
    RETURNS NULL;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_services_recalc
AFTER INSERT OR UPDATE OR DELETE
ON WorkOrderServices
FOR EACH ROW EXECUTE FUNCTION fn_recalc_total_cost();


CREATE TRIGGER trg_services_recalc
AFTER INSERT OR UPDATE OR DELETE
ON WorkOrderParts
FOR EACH ROW EXECUTE FUNCTION fn_recalc_total_cost();

--   Parts quantity measuring

CREATE OR REPLACE FUNCTION fn_parts_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.quantity > (SELECT stock_quantity FROM Parts WHERE id = NEW.part_id)
        THEN RAISE EXCEPTION 'Not enought parts (part_id = %)', NEW.part_id
    END IF;
    UPDATE Parts
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE id = NEW.part_id
    RETURN NEW
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_wop_stock
BEFORE INSERT 
ON WorkOrderParts
FOR EACH ROW EXECUTE FUNCTION fn_parts_stock();

--   Can't decrease mileage

CREATE OR REPLACE FUNCTION fn_mileage_check()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.mileage < OLD.mileage
    THEN RAISE EXCEPTION 'You cannot decrease mileage: % -> %', OLD.mileage, NEW.mileage;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_vehicle_mileage
BEFORE UPDATE OF mileage
ON Vehicles
FOR EACH ROW EXECUTE FUNCTION fn_mileage_check();

--   Order update changelog

CREATE OR REPLACE FUNCTION fn_log_status_change()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO ActionLog (user_id, action_type, entity_name, entity_id, details)
    VALUES (1, 'UPDATE', 'WorkOrders', NEW.id,
            'Status: ' || OLD.status || ' -> ' || NEW.status);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_wo_status_log
AFTER UPDATE OF status ON WorkOrders
FOR EACH ROW
WHEN (OLD.status IS DISTINCT FROM NEW.status)
EXECUTE FUNCTION fn_log_status_change();


-- 2. Procedures

--   add service to the order

CREATE OR REPLACE PROCEDURE sp_add_service_to_order(
    p_order_id   INT,
    p_service_id INT,
    p_quantity   INT DEFAULT 1
)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO WorkOrderServices (work_order_id, service_id, quantity, price_at_order)
    SELECT p_order_id, id, p_quantity, base_price
    FROM Services
    WHERE id = p_service_id;
END;
$$;


CALL sp_add_service_to_order(4, 2);
CALL sp_add_service_to_order(4, 3, 2);

--   Add parts to the order

CREATE OR REPLACE PROCEDURE sp_add_part_to_order(
    p_order_id INT,
    p_part_id  INT,
    p_quantity INT DEFAULT 1
)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO WorkOrderParts (work_order_id, part_id, quantity, price_at_order)
    SELECT p_order_id, id, p_quantity, unit_price
    FROM Parts
    WHERE id = p_part_id;
END;
$$;


CALL sp_add_part_to_order(4, 1, 2);

--   Change order status

CREATE OR REPLACE PROCEDURE sp_change_order_status(
    p_order_id   INT,
    p_new_status VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE WorkOrders
    SET status = p_new_status,
        closed_at = CASE WHEN p_new_status IN ('done', 'cancelled') THEN now() END
    WHERE id = p_order_id;
    IF p_new_status = 'done' THEN
        INSERT INTO Payment (work_order_id, amount_due)
        SELECT id, COALESCE(total_cost, 0)
        FROM WorkOrders
        WHERE id = p_order_id
    END IF;
END;
$$;


CALL sp_change_order_status(4, 'in_progress');
CALL sp_change_order_status(4, 'done');

--   Pay order

CREATE OR REPLACE PROCEDURE sp_pay_order(p_order_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE Payment
    SET payment_status = 'paid',
        paid_at = now()
    WHERE work_order_id = p_order_id
      AND payment_status <> 'paid';
END;
$$;


CALL sp_pay_order(4);