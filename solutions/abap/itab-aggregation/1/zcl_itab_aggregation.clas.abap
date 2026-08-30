CLASS zcl_itab_aggregation DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES group TYPE c LENGTH 1.
    TYPES: BEGIN OF initial_numbers_type,
             group  TYPE group,
             number TYPE i,
           END OF initial_numbers_type,
           initial_numbers TYPE STANDARD TABLE OF initial_numbers_type WITH EMPTY KEY.

    TYPES: BEGIN OF aggregated_data_type,
             group   TYPE group,
             count   TYPE i,
             sum     TYPE i,
             min     TYPE i,
             max     TYPE i,
             average TYPE f,
           END OF aggregated_data_type,
           aggregated_data TYPE STANDARD TABLE OF aggregated_data_type WITH EMPTY KEY.

    METHODS perform_aggregation
      IMPORTING
        initial_numbers        TYPE initial_numbers
      RETURNING
        VALUE(aggregated_data) TYPE aggregated_data.
  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS zcl_itab_aggregation IMPLEMENTATION.
  METHOD perform_aggregation.
    LOOP AT initial_numbers INTO DATA(wa_num)
         GROUP BY ( group = wa_num-group )
         ASCENDING
         ASSIGNING FIELD-SYMBOL(<group_key>).

      DATA(agg_row) = VALUE aggregated_data_type(
        group = <group_key>-group
        min   = 2147483647
        max   = -2147483648
      ).

      LOOP AT GROUP <group_key> INTO DATA(member).
        agg_row-count   += 1.
        agg_row-sum     += member-number.
        agg_row-min     = nmin( val1 = agg_row-min val2 = member-number ).
        agg_row-max     = nmax( val1 = agg_row-max val2 = member-number ).
      ENDLOOP.

      agg_row-average = agg_row-sum / agg_row-count.
      APPEND agg_row TO aggregated_data.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.