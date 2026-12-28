create unique index wksp_wsdosrm.hao_tunidadmoto_placa_uk on
    wksp_wsdosrm.hao_tunidadmoto (
        unidadmoto_placa
    );


-- sqlcl_snapshot {"hash":"4cb7124e2358b9ad95459c72c49fa0fbf5416dac","type":"INDEX","name":"HAO_TUNIDADMOTO_PLACA_UK","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <UNIQUE></UNIQUE>\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TUNIDADMOTO_PLACA_UK</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TUNIDADMOTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>UNIDADMOTO_PLACA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}