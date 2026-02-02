@EndUserText.label: 'Employee Projection View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity ZC_Employee
  provider contract transactional_query
  as projection on ZI_Employee
{
  key EmpId,
      Name,
      ModulWissen,
      TechWissen,
      ProcWissen,

      _Tickets : redirected to ZC_Ticket
}
