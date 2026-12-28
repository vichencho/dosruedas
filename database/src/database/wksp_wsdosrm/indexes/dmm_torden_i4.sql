create index wksp_wsdosrm.dmm_torden_i4 on
    wksp_wsdosrm.dmm_torden (
        orden_tusuario
    );


-- sqlcl_snapshot {"hash":"acc58419d260e1acf87e3576d1e9291e90b74054","type":"INDEX","name":"DMM_TORDEN_I4","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDEN_I4</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TUSUARIO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}