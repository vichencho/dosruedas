create index wksp_wsdosrm.hao_producto_tmarca on
    wksp_wsdosrm.hao_tproducto (
        producto_tmarca
    );


-- sqlcl_snapshot {"hash":"00bc2cd0ae9801657173c45d64e4c9ac39e10f26","type":"INDEX","name":"HAO_PRODUCTO_TMARCA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_PRODUCTO_TMARCA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_TMARCA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}