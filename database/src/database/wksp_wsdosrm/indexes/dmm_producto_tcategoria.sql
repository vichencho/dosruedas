create index wksp_wsdosrm.dmm_producto_tcategoria on
    wksp_wsdosrm.dmm_tproducto (
        producto_tcategoria
    );


-- sqlcl_snapshot {"hash":"f979b5a3b7d0fce403a26b1ce704bc74c714f249","type":"INDEX","name":"DMM_PRODUCTO_TCATEGORIA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_PRODUCTO_TCATEGORIA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_TCATEGORIA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}