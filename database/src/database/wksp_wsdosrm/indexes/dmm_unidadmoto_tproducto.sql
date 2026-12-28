create index wksp_wsdosrm.dmm_unidadmoto_tproducto on
    wksp_wsdosrm.dmm_tunidadmoto (
        unidadmoto_tproducto
    );


-- sqlcl_snapshot {"hash":"46b064313b58b0bb8927e3580f841289640983a8","type":"INDEX","name":"DMM_UNIDADMOTO_TPRODUCTO","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DMM_UNIDADMOTO_TPRODUCTO</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DMM_TUNIDADMOTO</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>UNIDADMOTO_TPRODUCTO</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}