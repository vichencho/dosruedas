create index wksp_wsdosrm.hao_tproducto_producto_idx on
    wksp_wsdosrm.hao_tproducto (
        producto_producto
    );


-- sqlcl_snapshot {"hash":"aa9682bc76375ba035fd603cca5322233f33e5e9","type":"INDEX","name":"HAO_TPRODUCTO_PRODUCTO_IDX","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TPRODUCTO_PRODUCTO_IDX</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_PRODUCTO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}