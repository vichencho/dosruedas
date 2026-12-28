create index wksp_wsdosrm.dmm_tproducto_producto_idx on
    wksp_wsdosrm.dmm_tproducto (
        producto_producto
    );


-- sqlcl_snapshot {"hash":"f2d3a214b25cd34101b9e8b47bcee4242442d0f1","type":"INDEX","name":"DMM_TPRODUCTO_PRODUCTO_IDX","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TPRODUCTO_PRODUCTO_IDX</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TPRODUCTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>PRODUCTO_PRODUCTO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}