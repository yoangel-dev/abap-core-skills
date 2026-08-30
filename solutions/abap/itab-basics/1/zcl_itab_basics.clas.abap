CLASS zcl_itab_basics DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES group TYPE c LENGTH 1.
    TYPES: BEGIN OF initial_type,
             group       TYPE group,
             number      TYPE i,
             description TYPE string,
           END OF initial_type,
           itab_data_type TYPE STANDARD TABLE OF initial_type WITH EMPTY KEY.

    METHODS fill_itab
      RETURNING VALUE(initial_data) TYPE itab_data_type.

    METHODS add_to_itab
      IMPORTING initial_data TYPE itab_data_type
      RETURNING VALUE(updated_data) TYPE itab_data_type.

    METHODS sort_itab
      IMPORTING initial_data TYPE itab_data_type
      RETURNING VALUE(updated_data) TYPE itab_data_type.

    METHODS search_itab
      IMPORTING initial_data TYPE itab_data_type
      RETURNING VALUE(result_index) TYPE i.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_itab_basics IMPLEMENTATION.

  METHOD fill_itab.
    " Inicialización masiva: más rápido que múltiples APPEND
    initial_data = VALUE #(
      ( group = 'A' number = 10  description = 'Group A-2' )
      ( group = 'B' number = 5   description = 'Group B' )
      ( group = 'A' number = 6   description = 'Group A-1' )
      ( group = 'C' number = 22  description = 'Group C-1' )
      ( group = 'A' number = 13  description = 'Group A-3' )
      ( group = 'C' number = 500 description = 'Group C-2' )
    ).
  ENDMETHOD.

  METHOD add_to_itab.
    " Uso de BASE para añadir sin copiar manualmente toda la tabla
    updated_data = VALUE #( BASE initial_data 
      ( group = 'A' number = 19 description = 'Group A-4' ) 
    ).
  ENDMETHOD.

  METHOD sort_itab.
    updated_data = initial_data.
    " El motor de SAP optimiza el SORT interno
    SORT updated_data BY group ASCENDING number DESCENDING.
  ENDMETHOD.

  METHOD search_itab.
    " ELIMINAR: DATA(temp_data) = initial_data. (Esto causaba el timeout)
    " LINE_INDEX es una función nativa que busca directamente en el índice
    result_index = LINE_INDEX( initial_data[ number = 6 ] ).
  ENDMETHOD.

ENDCLASS.