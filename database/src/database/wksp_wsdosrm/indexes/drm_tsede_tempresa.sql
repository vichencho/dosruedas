create index wksp_wsdosrm.drm_tsede_tempresa on
    wksp_wsdosrm.drm_tsede (
        sede_tempresa
    );


-- sqlcl_snapshot {"hash":"da078713ff5e4ebad7ea71f1d3be12a31deac2e4","type":"INDEX","name":"DRM_TSEDE_TEMPRESA","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TSEDE_TEMPRESA</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TSEDE</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>SEDE_TEMPRESA</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}