create index wksp_wsdosrm.dmm_torden_sede_i6 on
    wksp_wsdosrm.dmm_torden (
        orden_tsede
    );


-- sqlcl_snapshot {"hash":"a8ec47964bdbb01368051fb3032c38a295331b28","type":"INDEX","name":"DMM_TORDEN_SEDE_I6","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TORDEN_SEDE_I6</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TSEDE</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}