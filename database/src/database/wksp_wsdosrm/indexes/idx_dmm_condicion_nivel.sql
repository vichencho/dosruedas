create index wksp_wsdosrm.idx_dmm_condicion_nivel on
    wksp_wsdosrm.dmm_tcondicion (
        condicion_nivel
    );


-- sqlcl_snapshot {"hash":"5896bc4db4b96a17b66659b14c56c29781c33eed","type":"INDEX","name":"IDX_DMM_CONDICION_NIVEL","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>IDX_DMM_CONDICION_NIVEL</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TCONDICION</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>CONDICION_NIVEL</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}