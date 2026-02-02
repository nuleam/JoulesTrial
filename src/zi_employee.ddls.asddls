@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Employee Interface View'
define root view entity ZI_Employee
  as select from zemp_skills
  association [0..*] to ZI_Ticket as _Tickets on $projection.EmpId = _Tickets.EmpId
{
  key emp_id       as EmpId,
      name         as Name,
      modul_wissen as ModulWissen,
      tech_wissen  as TechWissen,
      proc_wissen  as ProcWissen,

      _Tickets
}
