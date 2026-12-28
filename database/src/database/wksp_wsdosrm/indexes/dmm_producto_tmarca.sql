create index wksp_wsdosrm.dmm_producto_tmarca on
    wksp_wsdosrm.dmm_tproducto (
        producto_tmarca
    );


-- sqlcl_snapshot {"hash":"b86751ff6268195e8f99a86357fdb632e07a5149","type":"INDEX","name":"DMM_PRODUCTO_TMARCA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_PRODUCTO_TMARCA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_TMARCA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}