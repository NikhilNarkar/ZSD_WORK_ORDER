@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface for Work Order'
@ObjectModel.supportedCapabilities: [ #OUTPUT_FORM_DATA_PROVIDER ]
define root view entity ZI_WORK_ORD
  as select from I_SalesOrder as Header
  
  
  left outer join I_SalesOrderPartner as SoldTo 
    on  Header.SalesOrder = SoldTo.SalesOrder
    and SoldTo.PartnerFunction = 'AG'
    
  left outer join I_Address_2 as SoldToAddr 
    on SoldTo.AddressID = SoldToAddr.AddressID
    
      left outer join I_Businesspartnertaxnumber as sOLDToGST 
    on  SoldTo.Customer = sOLDToGST.BusinessPartner
    and sOLDToGST.BPTaxType = 'IN3'
    
  
  left outer join I_SalesOrderPartner as ShipTo 
    on  Header.SalesOrder = ShipTo.SalesOrder
    and ShipTo.PartnerFunction     = 'WE'

  left outer join I_Address_2 as ShipToAddr 
    on ShipTo.AddressID = ShipToAddr.AddressID
    
    left outer join I_Businesspartnertaxnumber as ShipToGST 
    on  ShipTo.Customer = ShipToGST.BusinessPartner
    and ShipToGST.BPTaxType = 'IN3'

  
  left outer join I_BusPartAddrDepdntTaxNmbr as soldgst
    on  SoldTo.AddressID = soldgst.BusinessPartnerAddressID 
    and soldgst.BPTaxType = 'IN3'  

  
  left outer join I_BusPartAddrDepdntTaxNmbr as shipgst
    on  ShipTo.AddressID = shipgst.BusinessPartnerAddressID 
    and shipgst.BPTaxType = 'IN3'  
    
  
  left outer join ZI_WO_TAX_SUM as TaxSum
    on Header.SalesOrder = TaxSum.SalesOrder

  left outer join ztb_payterms as pt
    on  Header.CustomerPaymentTerms = pt.payment_terms

  left outer join I_RegionText as rt
    on  SoldToAddr.Region  = rt.Region
    and SoldToAddr.Country = rt.Country
    and rt.Language        = $session.system_language

  left outer join I_RegionText as rts
    on  ShipToAddr.Region  = rts.Region
    and ShipToAddr.Country = rts.Country
    and rts.Language       = $session.system_language

  left outer join I_CountryText as ct
    on  SoldToAddr.Country = ct.Country
    and ct.Language        = $session.system_language

  left outer join I_CountryText as cts
    on  ShipToAddr.Country = cts.Country
    and cts.Language       = $session.system_language
    
 
    
    left outer join I_IncotermsClassificationText as inco
    on Header.IncotermsClassification = inco.IncotermsClassification
    
  composition [0..*] of ZI_WORK_ORD_ITEM as _Items
{
  key Header.SalesOrder,
  
      Header.SalesOrderDate,
      Header.PurchaseOrderByCustomer,
      Header.CustomerPurchaseOrderDate,
      inco.IncotermsClassificationName,
      Header.IncotermsTransferLocation,
      Header.CustomerPaymentTerms,


      pt.payment_desc,
      Header.YY1_SpecialRemark_SDH as SpecialRemark,


Header.YY1_ProjectPlan_SDH as Project,
  
      case 

 when pt.payment_desc is null 
          or pt.payment_desc is initial 
          or pt.payment_desc = '' 
          or pt.payment_desc = ' ' 
        then pt.payment_desc 
        else pt.payment_desc 
      end as PaymentTermsDesc,
      Header.YY1_Inspection_SDH as Inspection,
      
      Header.YY1_AmendDate_SDH,
      Header.YY1_AmendNo_SDH,
      Header.YY1_GSTText_SDH,
      case 
      when soldgst.BPTaxNumber is null
      then sOLDToGST.BPTaxNumber
      else soldgst.BPTaxNumber
      end as SoldGST,
      
      case
      
      when shipgst.BPTaxNumber is null
      then ShipToGST.BPTaxNumber
      else shipgst.BPTaxNumber
      end as ShipGST,
      
      Header.YY1_ScrapNote_SDH,
      
      Header.TransactionCurrency,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Header.TotalNetAmount,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TaxSum.TotalIGST,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TaxSum.TotalCGST,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TaxSum.TotalSGST,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TaxSum.TotalTCS,
      
      TaxSum.IGSTRate,
      TaxSum.CGSTRate,
      TaxSum.SGSTRate,
      
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      coalesce( cast( TaxSum.TotalIGST as abap.dec(15,2) ), cast( 0 as abap.dec(15,2) ) ) + 
      coalesce( cast( TaxSum.TotalCGST as abap.dec(15,2) ), cast( 0 as abap.dec(15,2) ) ) + 
      coalesce( cast( TaxSum.TotalSGST as abap.dec(15,2) ), cast( 0 as abap.dec(15,2) ) ) as TotalGST,
      
      SoldToAddr.AddresseeFullName as SoldName,
      SoldToAddr.StreetPrefixName1 as SoldAddr1,
      SoldToAddr.StreetName as SoldAddr2,
      SoldToAddr.PostalCode as SoldPinCode,
      rt.RegionName as SoldState,
      
      ShipToAddr.AddresseeFullName as ShipName,
      ShipToAddr.StreetName as ShipAddr2,
      ShipToAddr.PostalCode as ShipPinCode, 
      rts.RegionName as ShipState,
      
      // ---- Sold-to: all address parts for the full address block ----
      SoldToAddr.HouseNumber        as SoldHouseNo,
      SoldToAddr.StreetPrefixName2  as SoldStreetPrefix2,
      SoldToAddr.StreetSuffixName1  as SoldStreetSuffix1,
      SoldToAddr.StreetSuffixName2  as SoldStreetSuffix2,
      SoldToAddr.DistrictName       as SoldDistrict,
      SoldToAddr.CityName           as SoldCity,
      ct.CountryName                as SoldCountry,

      // ---- Ship-to: all address parts for the full address block ----
      ShipToAddr.HouseNumber        as ShipHouseNo,
      ShipToAddr.StreetPrefixName1  as ShipAddr1,
      ShipToAddr.StreetPrefixName2  as ShipStreetPrefix2,
      ShipToAddr.StreetSuffixName1  as ShipStreetSuffix1,
      ShipToAddr.StreetSuffixName2  as ShipStreetSuffix2,
      ShipToAddr.DistrictName       as ShipDistrict,
      ShipToAddr.CityName           as ShipCity,
      cts.CountryName               as ShipCountry,

      SoldToAddr.OrganizationName1 as SoldToName,
      cast( concat_with_space( coalesce( SoldToAddr.StreetName, '' ),
            concat_with_space( coalesce( SoldToAddr.CityName, '' ),
            concat_with_space( coalesce( SoldToAddr.PostalCode, '' ), coalesce( SoldToAddr.Country, '' ), 1 ), 1 ), 1 )
      as abap.char(200) ) as SoldToAddressFull,
      
      ShipToAddr.OrganizationName1 as ShipToName,
      cast( concat_with_space( coalesce( ShipToAddr.StreetName, '' ),
            concat_with_space( coalesce( ShipToAddr.CityName, '' ),
            concat_with_space( coalesce( ShipToAddr.PostalCode, '' ), coalesce( ShipToAddr.Country, '' ), 1 ), 1 ), 1 )
      as abap.char(200) ) as ShipToAddressFull,
      
      _Items
}
where Header.OrganizationDivision <> '20'
