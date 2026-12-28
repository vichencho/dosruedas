create unique index wksp_wsdosrm.dmm_tunidadmoto_placa_uk on
    wksp_wsdosrm.dmm_tunidadmoto (
        unidadmoto_placa
    );


-- sqlcl_snapshot {"hash":"766348b31047ddc11c19b8cd495c2c3bfc912f28","type":"INDEX","name":"DMM_TUNIDADMOTO_PLACA_UK","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <UNIQUE></UNIQUE>\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_TUNIDADMOTO_PLACA_UK</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TUNIDADMOTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>UNIDADMOTO_PLACA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}