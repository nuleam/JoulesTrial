@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ticket Interface View'
define root view entity ZI_Ticket
  as select from zticket_skills
  association [0..1] to ZI_Employee as _Employee on $projection.EmpId = _Employee.EmpId
{
  key ticket_id   as TicketId,
      description as Description,
      status      as Status,
      emp_id      as EmpId,
      req_modul   as ReqModul,
      req_tech    as ReqTech,
      req_proc    as ReqProc,

      _Employee
}
