@EndUserText.label: 'Ticket Projection View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity ZC_Ticket
  provider contract transactional_query
  as projection on ZI_Ticket
{
  key TicketId,
      Description,
      Status,
      EmpId,
      ReqModul,
      ReqTech,
      ReqProc,

      _Employee : redirected to ZC_Employee
}
