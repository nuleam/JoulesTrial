CLASS lhc_Ticket DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS validateActiveTicket FOR VALIDATE ON SAVE
      IMPORTING keys FOR Ticket~validateActiveTicket.

    METHODS suggestEmployee FOR MODIFY
      IMPORTING keys FOR ACTION Ticket~suggestEmployee RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ZI_Ticket RESULT result.
ENDCLASS.

CLASS lhc_Ticket IMPLEMENTATION.
  METHOD get_instance_authorizations.
    " Grant all requested permissions for this prototype
    result = VALUE #( FOR key IN keys ( %tky = key-%tky
                                        %update = if_abap_behv=>auth-allowed
                                        %delete = if_abap_behv=>auth-allowed
                                        %action-suggestEmployee = if_abap_behv=>auth-allowed ) ).
  ENDMETHOD.

  METHOD validateActiveTicket.
    " Read ticket data
    READ ENTITIES OF zi_ticket IN LOCAL MODE
      ENTITY ZI_Ticket
        FIELDS ( Status EmpId ) WITH CORRESPONDING #( keys )
      RESULT DATA(tickets).

    LOOP AT tickets INTO DATA(ticket).
      IF ticket-Status = 'A' AND ticket-EmpId IS NOT INITIAL.
        " Check if employee already has an active ticket
        SELECT SINGLE FROM zticket_skills
          FIELDS ticket_id
          WHERE emp_id = @ticket-EmpId
            AND status = 'A'
            AND ticket_id <> @ticket-TicketId
          INTO @DATA(existing_active_ticket).

        IF sy-subrc = 0.
          APPEND VALUE #( %tky = ticket-%tky ) TO failed-zi_ticket.
          APPEND VALUE #( %tky = ticket-%tky
                          %msg = cl_abap_behv_message=>create_text(
                                   severity = if_abap_behv_message=>severity-error
                                   text     = 'Mitarbeiter hat bereits ein aktives Ticket.'
                                 )
                          %element-EmpId = if_abap_behv=>mk-on
                        ) TO reported-zi_ticket.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD suggestEmployee.
    " Read ticket requirements
    READ ENTITIES OF zi_ticket IN LOCAL MODE
      ENTITY ZI_Ticket
        FIELDS ( ReqModul ReqTech ReqProc ) WITH CORRESPONDING #( keys )
      RESULT DATA(tickets).

    " Fetch all available employees once (outside the loop)
    SELECT FROM zemp_skills AS emp
      LEFT OUTER JOIN zticket_skills AS tkt ON emp~emp_id = tkt~emp_id AND tkt~status = 'A'
      FIELDS emp~emp_id, emp~modul_wissen, emp~tech_wissen, emp~proc_wissen
      WHERE tkt~ticket_id IS NULL
      INTO TABLE @DATA(available_employees).

    LOOP AT tickets INTO DATA(ticket).
      DATA: best_emp_id TYPE sysuuid_x16,
            max_score   TYPE i VALUE -1.

      LOOP AT available_employees INTO DATA(emp).
        " Check if employee meets requirements
        IF emp-modul_wissen >= ticket-ReqModul AND
           emp-tech_wissen >= ticket-ReqTech AND
           emp-proc_wissen >= ticket-ReqProc.

           " Score = sum of skills
           DATA(score) = emp-modul_wissen + emp-tech_wissen + emp-proc_wissen.
           IF score > max_score.
             max_score = score.
             best_emp_id = emp-emp_id.
           ENDIF.
        ENDIF.
      ENDLOOP.

      IF best_emp_id IS NOT INITIAL.
        " Update the ticket with the best employee
        MODIFY ENTITIES OF zi_ticket IN LOCAL MODE
          ENTITY ZI_Ticket
            UPDATE FIELDS ( EmpId )
            WITH VALUE #( ( %tky = ticket-%tky EmpId = best_emp_id ) )
          REPORTED DATA(modify_reported).

        APPEND LINES OF modify_reported-zi_ticket TO reported-zi_ticket.

        " Remove selected employee from available list to avoid multiple assignments
        DELETE available_employees WHERE emp_id = best_emp_id.
      ENDIF.
    ENDLOOP.

    " Set result
    READ ENTITIES OF zi_ticket IN LOCAL MODE
      ENTITY ZI_Ticket
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(updated_tickets).

    result = VALUE #( FOR t IN updated_tickets ( %tky = t-%tky %param = t ) ).
  ENDMETHOD.
ENDCLASS.
