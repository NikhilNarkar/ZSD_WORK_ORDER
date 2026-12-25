@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Work Order Items'
@ObjectModel.supportedCapabilities: [ #OUTPUT_FORM_DATA_PROVIDER ]
define view entity ZI_WORK_ORD_ITEM
  as select from    I_SalesOrderItem               as Item
  
  
  left outer join ZI_WORK_ORD_CPHD_ITM as cphd
  on Item.SalesOrder = cphd.SalesOrder
  
  

    left outer join I_ProductPlantBasic            as PlantBasic on  Item.Product = PlantBasic.Product
                                                                 and Item.Plant   = PlantBasic.Plant

  // Left outer join to fetch item pricing conditions
    left outer join I_SalesOrderItemPricingElement as Pricing    on  Item.SalesOrder       = Pricing.SalesOrder
                                                                 and Item.SalesOrderItem   = Pricing.SalesOrderItem
                                                                 and Pricing.ConditionType = 'ZBAS'
                                                                 and Pricing.ConditionInactiveReason = ''
                                                                 
                                                                 
        left outer join I_SalesOrderItemPricingElement as PrcgZB00

                                                                 on  Item.SalesOrder        = PrcgZB00.SalesOrder

                                                                 and Item.SalesOrderItem    = PrcgZB00.SalesOrderItem

                                                                 and PrcgZB00.ConditionType = 'ZB00'
                                                                 and PrcgZB00.ConditionInactiveReason = ''

    left outer join I_SalesOrderItemPricingElement as PrcgZFII

                                                                 on  Item.SalesOrder        = PrcgZFII.SalesOrder

                                                                 and Item.SalesOrderItem    = PrcgZFII.SalesOrderItem

                                                                 and PrcgZFII.ConditionType = 'ZFII'
                                                                 and PrcgZFII.ConditionInactiveReason = ''      


  -- 4. IFI Condition (ZIFI)

    left outer join I_SalesOrderItemPricingElement as PrcgZIFI

                                                                 on  Item.SalesOrder        = PrcgZIFI.SalesOrder

                                                                 and Item.SalesOrderItem    = PrcgZIFI.SalesOrderItem

                                                                 and PrcgZIFI.ConditionType = 'ZIFI'
                                                                 and PrcgZIFI.ConditionInactiveReason = ''


    left outer join I_SalesOrderItemPricingElement as PrcgZFIH

                                                                 on  Item.SalesOrder        = PrcgZFIH.SalesOrder

                                                                 and Item.SalesOrderItem    = PrcgZFIH.SalesOrderItem

                                                                 and PrcgZFIH.ConditionType = 'ZFIH'
                                                                 and PrcgZFIH.ConditionInactiveReason = ''


    left outer join I_SalesOrderItemPricingElement as PrcgZHFS

                                                                 on  Item.SalesOrder        = PrcgZHFS.SalesOrder

                                                                 and Item.SalesOrderItem    = PrcgZHFS.SalesOrderItem

                                                                 and PrcgZHFS.ConditionType = 'ZHFS'
                                                                 and    PrcgZHFS.ConditionInactiveReason = ''


    left outer join I_SalesOrderItemPricingElement as PrcgZINH

                                                                 on  Item.SalesOrder        = PrcgZINH.SalesOrder

                                                                 and Item.SalesOrderItem    = PrcgZINH.SalesOrderItem

                                                                 and PrcgZINH.ConditionType = 'ZINH'
                                                                 and   PrcgZINH.ConditionInactiveReason = ''


  -- 5. INS Condition (ZINS)

    left outer join I_SalesOrderItemPricingElement as PrcgZINS

                                                                 on  Item.SalesOrder        = PrcgZINS.SalesOrder

                                                                 and Item.SalesOrderItem    = PrcgZINS.SalesOrderItem

                                                                 and PrcgZINS.ConditionType = 'ZINS'
                                                                 and PrcgZINS.ConditionInactiveReason = ''

  association to parent ZI_WORK_ORD as _Header on $projection.SalesOrder = _Header.SalesOrder
{
  key Item.SalesOrder,
  key Item.SalesOrderItem,

      Item.Material,
      Item.SalesOrderItemText                                                   as Description,

      // Custom fields from your XML schema
      Item.YY1_MaterialDescriptio_SDI                                           as CustomDescription,

      //      @Semantics.amount.currencyCode: 'Currency'
      //      Pricing.ConditionRateValue        as Price,

      @Semantics.amount.currencyCode: 'Currency'

      cast( coalesce( Pricing.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
      
      + cast( coalesce( PrcgZB00.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZFII.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZIFI.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZINH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZFIH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZHFS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZINS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) as Price,

      Pricing.ConditionCurrency                                                 as Currency,
      PlantBasic.ConsumptionTaxCtrlCode                                         as HSNCode,

      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      Item.OrderQuantity,
      Item.OrderQuantityUnit,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Item.NetAmount,

      //      @Semantics.amount.currencyCode: 'Currency'
      //      cast(
      //        cast( coalesce( Pricing.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) ) *
      //        cast( Item.OrderQuantity as abap.dec( 15, 2 ) )
      //      as abap.dec( 15, 2 ) )            as amt,

      @Semantics.amount.currencyCode: 'Currency'

      cast( Item.OrderQuantity as abap.dec( 15, 2 ) )

      * ( cast( coalesce( Pricing.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )
      + cast( coalesce( PrcgZB00.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZFII.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZINH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZFIH.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZHFS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZIFI.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      + cast( coalesce( PrcgZINS.ConditionRateValue, 0 ) as abap.dec( 15, 2 ) )

      )                                                                         as amt,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Item.TaxAmount,

      Item.TransactionCurrency,

      _Header
}

  where ( 
        ( cphd.SalesOrder is not null and Item.SalesOrderItemCategory = 'CPHD' )
        or 
        ( cphd.SalesOrder is null )
      )
